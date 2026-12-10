import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_provider.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../../../core/theme/cofit_avatar_colors.dart';
import '../../../avatar/domain/entity/avatar_look.dart';
import '../../../avatar/presentation/idle_avatar_figure.dart';
import '../../../growth/presentation/widget/body_color_sheet.dart';
import '../../domain/entity/user_profile_entity.dart';
import '../../provider/just_onboarded_provider.dart';
import '../../provider/user_profile_repository_provider.dart';

/// 首登 onboarding(stub 协议:无定稿设计,功能优先)。
/// 昵称必填;小人下面一排身体色(add-character-growth:首次进入时选一种,
/// 不选就是白色,之后在小人页可以改)。
/// 完成后写 users/{uid},AuthGate 监听 profile 流自动切入主壳。
class OnboardingPageView extends ConsumerStatefulWidget {
  const OnboardingPageView({required this.userId, super.key});

  final String userId;

  @override
  ConsumerState<OnboardingPageView> createState() => _OnboardingPageViewState();
}

class _OnboardingPageViewState extends ConsumerState<OnboardingPageView> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  String _bodyColor = CoFitAvatarColors.defaultKey;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final l10n = context.l10n;
    // await 之前取:保存成功后 AuthGate 可能已经把本页换掉,之后不能再用 ref。
    final analytics = ref.read(analyticsTrackerProvider);
    final justOnboarded = ref.read(justOnboardedProvider.notifier);
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    // 写入之前记下:主界面可能在 await 返回之前就出现(见 JustOnboardedNotifier.mark)。
    justOnboarded.mark(widget.userId);
    try {
      await ref
          .read(completeOnboardingUsecaseProvider)
          .execute(
            uid: widget.userId,
            nickname: _nicknameController.text,
            bodyColor: _bodyColor,
          );
      unawaited(analytics.log(AnalyticsEvents.onboardingCompleted));
      // 成功后无需导航:AuthGate watch userProfileProvider,流出新 profile 即切主壳。
    } catch (_) {
      justOnboarded.unmark(widget.userId);
      if (mounted) {
        setState(() {
          _errorMessage = l10n.profileSaveFailed;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.bgApp,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(CoFitDimens.spacing2xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: CoFitDimens.sizeAuthFormMaxWidth,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.profileOnboardingTitle,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: CoFitFontWeights.heading,
                      ),
                    ),
                    const SizedBox(height: CoFitDimens.spacingXs),
                    Text(
                      l10n.profileOnboardingSubtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: CoFitDimens.spacing2xl),
                    // 发光圆环 + bob 小人(#19b),颜色跟着下面选的走。
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: CoFitDimens.sizeAuthGlow,
                            height: CoFitDimens.sizeAuthGlow,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.primaryMain.withValues(
                                alpha: CoFitOpacities.faint,
                              ),
                              border: Border.all(
                                color: colors.primaryBorder,
                                width: CoFitDimens.borderWidthHairline,
                              ),
                            ),
                          ),
                          IdleAvatarFigure(
                            figureHeight: CoFitDimens.sizeFigureHero,
                            look: AvatarLook(bodyColor: _bodyColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: CoFitDimens.spacingLg),
                    Text(
                      l10n.profileOnboardingColorLabel,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: CoFitDimens.spacingSm),
                    BodyColorSwatches(
                      current: _bodyColor,
                      onPick: _isSubmitting
                          ? null
                          : (key) => setState(() => _bodyColor = key),
                    ),
                    const SizedBox(height: CoFitDimens.spacing2xl),
                    TextFormField(
                      controller: _nicknameController,
                      enabled: !_isSubmitting,
                      onChanged: (_) => setState(() {}),
                      maxLength: UserProfileEntity.nicknameMaxLength,
                      decoration: InputDecoration(
                        labelText: l10n.profileNicknameLabel,
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isEmpty) {
                          return l10n.profileNicknameRequired;
                        }
                        if (text.length > UserProfileEntity.nicknameMaxLength) {
                          return l10n.profileNicknameTooLong(
                            UserProfileEntity.nicknameMaxLength,
                          );
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: CoFitDimens.spacingLg),
                    SizedBox(
                      height: CoFitDimens.sizeMinTapTarget,
                      child: FilledButton(
                        // 空名禁用(#19b:lime@30% 底 + 半透字)
                        onPressed:
                            _isSubmitting ||
                                _nicknameController.text.trim().isEmpty
                            ? null
                            : _submit,
                        style: FilledButton.styleFrom(
                          disabledBackgroundColor: colors.primaryMain
                              .withValues(alpha: CoFitOpacities.disabledFill),
                          disabledForegroundColor: colors.primaryOn.withValues(
                            alpha: CoFitOpacities.disabledOn,
                          ),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: CoFitDimens.spacingLg,
                                height: CoFitDimens.spacingLg,
                                child: CircularProgressIndicator(
                                  strokeWidth: CoFitDimens.borderWidthFocus,
                                  color: colors.primaryOn,
                                ),
                              )
                            : Text(l10n.profileEnterApp),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: CoFitDimens.spacingMd),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.statusDanger),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
