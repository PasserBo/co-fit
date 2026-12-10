import 'sweat_wallet.dart';

/// 汗滴:钱包只读(服务端记账),花汗滴的事都交给服务端做。
/// 实现在 data/firebase_sweat_repository.dart。
abstract class SweatRepository {
  /// 钱包;还没有文档时发出空钱包。
  Stream<SweatWallet> watchWallet({required String userId});

  /// 给同房间的朋友送一件小礼物。成功返回送出之后的余额;
  /// 不成功抛 `GiftException`。
  Future<int> sendGift({
    required String roomId,
    required String toUid,
    required String giftKey,
  });
}
