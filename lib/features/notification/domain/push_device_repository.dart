/// 本人登记的推送设备(服务端按它发推送)。
abstract interface class PushDeviceRepository {
  /// [utcOffsetMinutes]:设备当地时间与 UTC 的差,服务端据此判断夜间不推送。
  /// [locale]:设备的界面语言键(`en` / `ja` / `zh-Hans` / `zh-Hant`),服务端据此选推送文案的语言。
  Future<void> register({
    required String userId,
    required String token,
    required int utcOffsetMinutes,
    required String locale,
  });

  Future<void> unregister({required String userId, required String token});
}
