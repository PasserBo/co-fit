import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/legal/legal_links.dart';
import '../../../../core/widget/cofit_confirm_sheet.dart';

import '../../../action/presentation/action_template_usecase_provider.dart';
import '../../../action/provider/action_decks_provider.dart';
import '../../../action/presentation/view/workout_history_page_view.dart';
import '../../../action/provider/action_session_history_providers.dart';
import '../../../profile/domain/entity/user_profile_entity.dart';
import '../../../profile/provider/user_profile_provider.dart';
import '../../../profile/provider/delete_account_provider.dart';
import '../../../profile/provider/user_profile_repository_provider.dart';
import '../../../notification/domain/entity/push_permission_status.dart';
import '../../../notification/provider/notification_providers.dart';
import '../../../room/presentation/view/my_rooms_page_view.dart';
import '../../../room/presentation/view/room_create_page_view.dart';
import '../../../room/presentation/view/room_discover_page_view.dart';
import '../../domain/repository/auth_repository.dart';
import '../../usecase/sign_out_usecase.dart';
import '../user_bootstrap_provider.dart';
import '../widget/my_page_body.dart';

/// 「我的」页(10a 形象优先,内容收敛到已实现功能)。
/// 编辑形象为 v2 功能,首版不放入口(onEditAvatar 留空即隐藏按钮)。
class MyPageView extends ConsumerWidget {
  const MyPageView({
    required this.user,
    required this.signOutUsecase,
    super.key,
  });

  final User user;
  final SignOutUsecase signOutUsecase;

  String get _handle {
    final id = user.uid;
    return id.length <= 6 ? id : id.substring(0, 6);
  }

  String _fallbackDisplayName() {
    final email = user.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return '匿名用户';
  }

  Future<void> _editNickname(
    BuildContext context,
    WidgetRef ref,
    UserProfileEntity profile,
  ) async {
    final newNickname = await showCoFitTextInputSheet(
      context,
      title: '编辑昵称',
      label: '昵称',
      initialValue: profile.nickname,
      maxLength: UserProfileEntity.nicknameMaxLength,
    );
    if (newNickname == null ||
        newNickname.isEmpty ||
        newNickname == profile.nickname) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    try {
      await ref
          .read(updateProfileUsecaseProvider)
          .execute(profile.copyWith(nickname: newNickname));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('昵称保存失败,请重试')));
      }
    }
  }

  Future<void> _openLegal(BuildContext context, Uri uri) async {
    final opened = await LegalLinks.open(uri);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('无法打开:$uri')));
    }
  }

  /// 伙伴开始运动推送的总开关;打开时若没问过系统权限会顺带请求。
  Future<void> _setPartnerStartPush(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final analytics = ref.read(analyticsTrackerProvider);
    final before = ref.read(pushPermissionStatusProvider).value;
    try {
      final after = await ref
          .read(setPartnerStartPushUsecaseProvider)
          .execute(userId: user.uid, enabled: enabled);
      unawaited(
        analytics.log(AnalyticsEvents.pushSettingChanged, {
          AnalyticsEvents.pEnabled: AnalyticsEvents.flag(enabled),
        }),
      );
      if (before == PushPermissionStatus.notDetermined &&
          after != PushPermissionStatus.notDetermined) {
        unawaited(
          analytics.log(AnalyticsEvents.pushPermissionResult, {
            AnalyticsEvents.pSource: AnalyticsEvents.sourceSettings,
            AnalyticsEvents.pResult: after.canReceive
                ? AnalyticsEvents.resultGranted
                : AnalyticsEvents.resultDenied,
          }),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('设置保存失败,请重试')));
      }
    } finally {
      ref.invalidate(pushPermissionStatusProvider);
    }
  }

  /// iOS 本 App 的系统设置页(通知开关在里面)。
  Future<void> _openSystemSettings(BuildContext context) async {
    final opened = await launchUrl(Uri.parse('app-settings:'));
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('请在「设置 → CoFit → 通知」中允许通知')),
        );
    }
  }

  /// 删除账号(Apple 上架要求)。二次确认 → 重认证 → 清数据 → 注销。
  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showCoFitConfirmSheet(
      context,
      title: '删除账号?',
      message:
          '将永久删除:你的资料与昵称、全部牌组与自建卡、运动历史记录,'
          '并退出所有房间(你创建的房间会被解散)。此操作不可撤销。',
      confirmLabel: '删除账号',
      danger: true,
      icon: Icons.delete_forever_outlined,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    // 删除过程中 users/{uid} 会先被清掉,AuthGate 随之把本页换成 onboarding /
    // 登录页,context 会失效。所以进度框与提示都用事先取好的 navigator / messenger,
    // 按路由本身关闭,成功或失败都关。
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final progress = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    unawaited(navigator.push(progress));
    void closeProgress() {
      if (progress.isActive) {
        navigator.removeRoute(progress);
      }
    }

    void showMessage(String text) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }

    try {
      await ref.read(deleteAccountUsecaseProvider).execute(userId: user.uid);
      // 成功后 authStateChanges 会把 AuthGate 切回登录页,无需手动导航。
      closeProgress();
    } on AuthCancelledException {
      closeProgress();
    } on ReauthenticationRequiredException {
      closeProgress();
      showMessage('为安全起见,请先退出登录并重新登录后再删除账号');
    } catch (error) {
      closeProgress();
      showMessage('删除失败,请检查网络后重试');
      debugPrint('delete account failed: $error');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomCount = ref.watch(
      userBootstrapProvider.select((s) => s.joinedRoomIds.length),
    );
    final deckCount = ref.watch(actionDecksProvider).value?.length ?? 0;
    final cardCount = ref.watch(templateCardsProvider).value?.length ?? 0;
    final profile = ref.watch(userProfileProvider).value;
    final hasSessionData = ref.watch(recentSessionsProvider).hasValue;
    final totals = ref.watch(sessionTotalsProvider);
    final pushSettings = ref.watch(notificationSettingsProvider).value;
    final pushPermission = ref.watch(pushPermissionStatusProvider).value;

    return Scaffold(
      body: SafeArea(
        child: MyPageBody(
          displayName: profile?.nickname ?? _fallbackDisplayName(),
          handle: _handle,
          email: user.email,
          roomCount: roomCount,
          deckCount: deckCount,
          cardCount: cardCount,
          sessionCount: hasSessionData ? totals.count : null,
          totalDurationMin: hasSessionData
              ? totals.totalDurationSec ~/ 60
              : null,
          onEditNickname: profile == null
              ? null
              : () => _editNickname(context, ref, profile),
          onOpenHistory: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WorkoutHistoryPageView(),
              ),
            );
          },
          onOpenMyRooms: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MyRoomsPageView(userId: user.uid),
            ),
          ),
          onDiscoverRooms: () =>
              RoomDiscoverPageView.push(context, userId: user.uid),
          onCreateRoom: () =>
              RoomCreatePageView.push(context, userId: user.uid),
          onSignOut: () async {
            await signOutUsecase.execute();
          },
          onDeleteAccount: () => _deleteAccount(context, ref),
          onOpenPrivacyPolicy: () =>
              _openLegal(context, LegalLinks.privacyPolicy),
          onOpenTerms: () => _openLegal(context, LegalLinks.termsOfService),
          partnerStartPushOn: pushSettings?.partnerStartEnabled,
          onPartnerStartPushChanged: (enabled) =>
              _setPartnerStartPush(context, ref, enabled),
          onOpenSystemNotificationSettings:
              pushPermission == PushPermissionStatus.denied
              ? () => _openSystemSettings(context)
              : null,
        ),
      ),
    );
  }
}
