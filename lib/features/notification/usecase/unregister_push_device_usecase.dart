import 'dart:async';

import '../domain/push_device_repository.dart';
import '../domain/push_messaging_gateway.dart';

/// 退出登录前:撤掉本设备的登记并作废 token。
///
/// 撤登记失败或迟迟不回(离线时 Firestore 的 delete 不报错,而是一直等服务端确认)
/// 也要作废 token——否则旧 token 留在旧账号名下,同一台设备换账号登录后
/// 会收到旧账号的推送。所以撤登记只等 [unregisterTimeout]。
class UnregisterPushDeviceUsecase {
  UnregisterPushDeviceUsecase(
    this._gateway,
    this._devices, {
    this.unregisterTimeout = const Duration(seconds: 2),
  });

  final PushMessagingGateway _gateway;
  final PushDeviceRepository _devices;
  final Duration unregisterTimeout;

  Future<void> execute({required String userId}) async {
    try {
      final token = await _gateway.token();
      if (token != null && token.isNotEmpty) {
        await _devices
            .unregister(userId: userId, token: token)
            .timeout(unregisterTimeout);
      }
    } finally {
      await _gateway.deleteToken();
    }
  }
}
