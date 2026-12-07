import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/flags/feature_flags_provider.dart';
import '../data/shared_preferences_app_update_prefs_repository.dart';
import '../domain/app_notice.dart';
import '../domain/app_update_prefs_repository.dart';
import '../domain/app_update_status.dart';

/// 这台设备上 App 的构建号(Info.plist 的 `CFBundleVersion`)。
/// 读不到 / 不是正整数 → null,规则按「不限制」处理。
final currentBuildNumberProvider = FutureProvider<int?>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return parseBuildNumber(info.buildNumber);
  } catch (error) {
    debugPrint('app_update: build number unavailable $error');
    return null;
  }
});

/// 当前处在哪一档。版本号或远程设置还没拿到时 = 不限制。
final appUpdateStatusProvider = Provider<AppUpdateStatus>((ref) {
  final flags = ref.watch(featureFlagsValueProvider);
  return resolveAppUpdateStatus(
    currentBuild: ref.watch(currentBuildNumberProvider).value,
    minSupportedBuild: flags.minSupportedBuild,
    recommendedBuild: flags.recommendedBuild,
  );
});

/// 远程设置里的建议版本(构建号);没有 / 填错 → null。
final recommendedBuildProvider = Provider<int?>((ref) {
  return parseBuildNumber(
    ref.watch(featureFlagsValueProvider.select((f) => f.recommendedBuild)),
  );
});

final appUpdatePrefsRepositoryProvider = Provider<AppUpdatePrefsRepository>((
  ref,
) {
  return SharedPreferencesAppUpdatePrefsRepository();
});

/// 远程设置里的公告(还没过滤「已关掉」)。
final appNoticeProvider = Provider<AppNotice?>((ref) {
  return AppNotice.parse(
    ref.watch(featureFlagsValueProvider.select((f) => f.appNotice)),
  );
});

/// 这台设备上关掉过的公告 id。
class DismissedNoticeIdsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() {
    return ref.watch(appUpdatePrefsRepositoryProvider).dismissedNoticeIds();
  }

  /// 立刻从界面上拿掉,再写本机(写失败也不让它回来:下次打开 App 才可能再出现)。
  Future<void> dismiss(String id) async {
    state = AsyncData({...?state.value, id});
    try {
      await ref.read(appUpdatePrefsRepositoryProvider).dismissNotice(id);
    } catch (error) {
      debugPrint('app_update: dismiss notice failed $error');
    }
  }
}

final dismissedNoticeIdsProvider =
    AsyncNotifierProvider<DismissedNoticeIdsNotifier, Set<String>>(
      DismissedNoticeIdsNotifier.new,
    );

/// 房间页该显示的公告:有公告、且这台设备没关掉过它。
/// 「关掉过哪些」还没读到时先不显示(不让关掉过的公告闪一下)。
final visibleAppNoticeProvider = Provider<AppNotice?>((ref) {
  final notice = ref.watch(appNoticeProvider);
  if (notice == null) {
    return null;
  }
  final dismissed = ref.watch(dismissedNoticeIdsProvider).value;
  if (dismissed == null || dismissed.contains(notice.id)) {
    return null;
  }
  return notice;
});
