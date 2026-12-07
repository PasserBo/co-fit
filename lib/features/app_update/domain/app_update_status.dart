/// 这台设备上的 App 版本和开发者设定的版本线比,处在哪一档
/// (change add-launch-safety-net,spec `app-update-and-notice`)。
enum AppUpdateStatus {
  /// 不限制:版本够新,或拿不到 / 看不懂设置。
  upToDate,

  /// 低于建议版本(但不低于最低支持版本):提示一次,可以关掉。
  recommended,

  /// 低于最低支持版本:挡住整个 App,只能去更新。
  required,
}

/// 远程设置里的版本线(构建号)。空、不是正整数 → null(= 没有这条线)。
int? parseBuildNumber(String raw) {
  final value = int.tryParse(raw.trim());
  if (value == null || value <= 0) {
    return null;
  }
  return value;
}

/// 按构建号比较(不是比字符串:「10」比「9」新)。
///
/// [currentBuild] 读不到(null)时一律不限制——宁可放过,不能误挡。
/// 同时低于两条线时只算「必须更新」。
AppUpdateStatus resolveAppUpdateStatus({
  required int? currentBuild,
  required String minSupportedBuild,
  required String recommendedBuild,
}) {
  if (currentBuild == null) {
    return AppUpdateStatus.upToDate;
  }
  final minimum = parseBuildNumber(minSupportedBuild);
  if (minimum != null && currentBuild < minimum) {
    return AppUpdateStatus.required;
  }
  final recommended = parseBuildNumber(recommendedBuild);
  if (recommended != null && currentBuild < recommended) {
    return AppUpdateStatus.recommended;
  }
  return AppUpdateStatus.upToDate;
}

/// 建议更新要不要提示:同一个建议版本只提示一次;建议版本调高后再提示一次。
/// 调低(比上次提示过的还低)不再提示——已经提示过更新的版本了。
bool shouldPromptRecommendedUpdate({
  required int recommendedBuild,
  required int? lastPromptedBuild,
}) {
  return lastPromptedBuild == null || lastPromptedBuild < recommendedBuild;
}
