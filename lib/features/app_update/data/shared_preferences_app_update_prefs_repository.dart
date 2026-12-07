import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_update_prefs_repository.dart';

/// 存在本机(按设备,不分账号:更新提示和公告都是给这台设备上的 App 看的)。
class SharedPreferencesAppUpdatePrefsRepository
    implements AppUpdatePrefsRepository {
  static const _keyPromptedBuild = 'app_update.prompted_recommended_build';
  static const _keyDismissedNotices = 'app_update.dismissed_notice_ids';

  /// 关掉过的公告只留最近这么多条(公告 id 不复用,旧的留着没用)。
  static const _maxDismissed = 20;

  @override
  Future<int?> lastPromptedRecommendedBuild() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyPromptedBuild);
  }

  @override
  Future<void> markRecommendedBuildPrompted(int build) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPromptedBuild, build);
  }

  @override
  Future<Set<String>> dismissedNoticeIds() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(_keyDismissedNotices)};
  }

  @override
  Future<void> dismissNotice(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = [...?prefs.getStringList(_keyDismissedNotices)]..remove(id);
    ids.add(id);
    final kept = ids.length > _maxDismissed
        ? ids.sublist(ids.length - _maxDismissed)
        : ids;
    await prefs.setStringList(_keyDismissedNotices, kept);
  }
}
