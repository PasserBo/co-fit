/// 本机记住的两件事(只存这台设备,不上云):
/// 哪个建议版本已经提示过、哪些公告已经被关掉。
abstract class AppUpdatePrefsRepository {
  /// 上一次提示过的建议版本(构建号);没提示过为 null。
  Future<int?> lastPromptedRecommendedBuild();

  Future<void> markRecommendedBuildPrompted(int build);

  /// 关掉过的公告 id。
  Future<Set<String>> dismissedNoticeIds();

  Future<void> dismissNotice(String id);
}

class InMemoryAppUpdatePrefsRepository implements AppUpdatePrefsRepository {
  InMemoryAppUpdatePrefsRepository({int? promptedBuild, Set<String>? dismissed})
    : _promptedBuild = promptedBuild,
      _dismissed = {...?dismissed};

  int? _promptedBuild;
  final Set<String> _dismissed;

  @override
  Future<int?> lastPromptedRecommendedBuild() async => _promptedBuild;

  @override
  Future<void> markRecommendedBuildPrompted(int build) async {
    _promptedBuild = build;
  }

  @override
  Future<Set<String>> dismissedNoticeIds() async => {..._dismissed};

  @override
  Future<void> dismissNotice(String id) async {
    _dismissed.add(id);
  }
}
