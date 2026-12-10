import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase_room_week_repository.dart';
import '../domain/entity/room_week.dart';
import '../domain/room_week_repository.dart';
import '../domain/room_week_view.dart';

final roomWeekRepositoryProvider = Provider<RoomWeekRepository>((ref) {
  return FirebaseRoomWeekRepository();
});

/// 「现在」:判断哪一周是这一周用。测试里覆盖成固定时间。
final roomWeekClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// 房间最近的几周(原样,从新到旧)。读取失败(例如已经不是成员)当作没有。
final roomRecentWeeksProvider = StreamProvider.autoDispose
    .family<List<RoomWeek>, String>((ref, roomId) {
      return ref
          .watch(roomWeekRepositoryProvider)
          .watchRecentWeeks(roomId: roomId, limit: albumWeeks)
          .transform(
            StreamTransformer.fromHandlers(
              handleError: (_, _, sink) => sink.add(const []),
            ),
          );
    });

/// 这个房间的这一周、上一周、得过贴纸的周;还没读到时为 null。
/// 这一周结束的那一刻自动重算(开着房间跨过周一零点)。
final roomWeeksProvider = Provider.autoDispose.family<RoomWeeks?, String>((
  ref,
  roomId,
) {
  final weeks = ref.watch(roomRecentWeeksProvider(roomId)).value;
  if (weeks == null) {
    return null;
  }
  final now = ref.watch(roomWeekClockProvider)();
  final split = splitRoomWeeks(weeks, now);
  final current = split.current;
  if (current != null) {
    final timer = Timer(
      current.endsAt.difference(now) + const Duration(seconds: 1),
      ref.invalidateSelf,
    );
    ref.onDispose(timer.cancel);
  }
  return split;
});
