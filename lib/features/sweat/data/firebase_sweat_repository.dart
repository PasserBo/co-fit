import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import '../domain/gift.dart';
import '../domain/sweat_repository.dart';
import '../domain/sweat_wallet.dart';

/// 钱包读 `users/{uid}/stats/wallet`;送礼物调 callable `sendGift`(us-central1)。
class FirebaseSweatRepository implements SweatRepository {
  FirebaseSweatRepository({
    FirebaseFirestore Function()? firestore,
    FirebaseFunctions Function()? functions,
  }) : _firestore = firestore ?? (() => FirebaseFirestore.instance),
       _functions =
           functions ??
           (() => FirebaseFunctions.instanceFor(region: functionsRegion));

  static const String functionsRegion = 'us-central1';
  static const String sendGiftFunction = 'sendGift';
  static const Duration timeout = Duration(seconds: 15);

  /// 用到时才取:没初始化 Firebase 的测试里构造它不会出错。
  final FirebaseFirestore Function() _firestore;
  final FirebaseFunctions Function() _functions;

  @override
  Stream<SweatWallet> watchWallet({required String userId}) {
    return _firestore()
        .collection('users')
        .doc(userId)
        .collection('stats')
        .doc('wallet')
        .snapshots()
        .map((snapshot) => SweatWallet.fromMap(snapshot.data()));
  }

  @override
  Future<int> sendGift({
    required String roomId,
    required String toUid,
    required String giftKey,
  }) async {
    try {
      final result = await _functions()
          .httpsCallable(
            sendGiftFunction,
            options: HttpsCallableOptions(timeout: timeout),
          )
          .call<Object?>({
            'roomId': roomId,
            'toUid': toUid,
            'giftKey': giftKey,
          });
      return balanceFromResponse(result.data);
    } on FirebaseFunctionsException catch (e) {
      throw GiftException(failureOfCode(e.code));
    } on GiftException {
      rethrow;
    } catch (_) {
      throw const GiftException(GiftFailure.unavailable);
    }
  }

  /// 服务端的错误码 → 没成功的原因。
  @visibleForTesting
  static GiftFailure failureOfCode(String code) => switch (code) {
    'already-exists' => GiftFailure.alreadySent,
    'resource-exhausted' => GiftFailure.notEnough,
    'failed-precondition' || 'invalid-argument' => GiftFailure.notAllowed,
    _ => GiftFailure.unavailable,
  };

  /// 函数返回 `{balance}`。
  @visibleForTesting
  static int balanceFromResponse(Object? data) {
    final balance = data is Map ? data['balance'] : null;
    if (balance is! num || balance < 0) {
      throw const GiftException(GiftFailure.unavailable);
    }
    return balance.toInt();
  }
}
