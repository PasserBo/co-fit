// Firestore 文档: users/{uid}/inbox/{itemId}(朋友留给我的小事:加油、跟我一起做了一张)。
// 形状与规则见 docs/spec/changes/add-cheer/design.md §4。
import 'package:freezed_annotation/freezed_annotation.dart';

part 'inbox_item.freezed.dart';

/// 记录的种类。键只加不改;客户端只能创建这里列的种类,带价值的种类由服务端写。
abstract final class InboxItemTypes {
  static const cheer = 'cheer';
  static const follow = 'follow';

  /// 小礼物(change add-sweat-drops):只由服务端写。
  static const gift = 'gift';

  static const all = {cheer, follow, gift};
}

@freezed
abstract class InboxItem with _$InboxItem {
  const InboxItem._();

  const factory InboxItem({
    required String id,
    required String type,

    /// 谁做的。不存昵称:显示时现读对方资料。
    required String fromUid,
    required String roomId,

    /// 加油:被加油的人那张卡的 sessionId;跟做:跟做的人自己这张卡的 sessionId。
    required String sessionId,

    /// 加油的表情键(见 `CheerEmojis`)。
    String? emoji,

    /// 那张卡的名字(发出的人看到的写法)。
    String? cardName,

    /// 小礼物的键(见 `GiftKeys`)。
    String? giftKey,

    /// 服务端时间;本机刚写、还没确认时为 null。
    DateTime? createdAt,
  }) = _InboxItem;

  /// 文档 id:同一张卡一个人只能留一条。
  static String idOf({
    required String type,
    required String fromUid,
    required String sessionId,
  }) => '${type}_${fromUid}_$sessionId';

  /// 自己要留给别人的一条(id 按规则算好)。
  factory InboxItem.outgoing({
    required String type,
    required String fromUid,
    required String roomId,
    required String sessionId,
    String? emoji,
    String? cardName,
  }) => InboxItem(
    id: idOf(type: type, fromUid: fromUid, sessionId: sessionId),
    type: type,
    fromUid: fromUid,
    roomId: roomId,
    sessionId: sessionId,
    emoji: emoji,
    cardName: cardName,
  );

  /// 创建文档用的字段(`createdAt` 由 repository 填服务端时间)。
  Map<String, dynamic> toCreateMap() => {
    'type': type,
    'fromUid': fromUid,
    'roomId': roomId,
    'sessionId': sessionId,
    if (emoji != null && emoji!.isNotEmpty) 'emoji': emoji,
    if (cardName != null && cardName!.trim().isNotEmpty)
      'cardName': cardName!.trim(),
  };

  /// 这个版本不认识的种类、缺必需字段 → null(不显示)。永不抛出。
  static InboxItem? fromMap(String id, Map<String, dynamic>? source) {
    if (source == null) {
      return null;
    }
    final type = _text(source['type']);
    final fromUid = _text(source['fromUid']);
    if (type == null || fromUid == null || !InboxItemTypes.all.contains(type)) {
      return null;
    }
    return InboxItem(
      id: id,
      type: type,
      fromUid: fromUid,
      roomId: _text(source['roomId']) ?? '',
      sessionId: _text(source['sessionId']) ?? '',
      emoji: _text(source['emoji']),
      cardName: _text(source['cardName']),
      giftKey: _text(source['giftKey']),
      createdAt: _time(source['createdAt']),
    );
  }

  static String? _text(Object? value) {
    final text = value is String ? value.trim() : null;
    return text == null || text.isEmpty ? null : text;
  }

  static DateTime? _time(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value == null || value is String || value is num || value is bool) {
      return null;
    }
    try {
      final date = (value as dynamic).toDate();
      return date is DateTime ? date : null;
    } catch (_) {
      return null;
    }
  }
}
