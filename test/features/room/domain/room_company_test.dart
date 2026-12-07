import 'package:cofit/features/room/domain/room_company.dart';
import 'package:flutter_test/flutter_test.dart';

RoomCompanyMember online(String id) => (userId: id, exercising: false);
RoomCompanyMember exercising(String id) => (userId: id, exercising: true);

void main() {
  RoomCompany of(
    List<List<RoomCompanyMember>> rooms, {
    Set<String>? blocked = const {},
  }) => roomCompanyOf(rooms: rooms, selfUserId: 'me', blockedIds: blocked);

  test('只有自己:0 人、没人在运动', () {
    expect(
      of([
        [exercising('me')],
      ]),
      RoomCompany.none,
    );
  });

  test('没加入任何房间:0 人', () {
    expect(of([]), RoomCompany.none);
  });

  test('1 人在线、没在运动', () {
    expect(
      of([
        [exercising('me'), online('a')],
      ]),
      const RoomCompany(othersActive: 1, othersExercising: false),
    );
  });

  test('3 人在线:封顶为 2', () {
    expect(
      of([
        [online('me'), online('a'), online('b'), exercising('c')],
      ]),
      const RoomCompany(othersActive: 2, othersExercising: true),
    );
  });

  test('对方离线(不在在线名单里)不算', () {
    // 房间成员名单里有 a,但在线名单里只有自己
    expect(
      of([
        [online('me')],
      ]),
      RoomCompany.none,
    );
  });

  test('多个房间:取在线的别人最多的那个', () {
    expect(
      of([
        [online('me'), exercising('a')],
        [online('me'), online('b'), online('c')],
      ]),
      const RoomCompany(othersActive: 2, othersExercising: false),
    );
  });

  test('多个房间人数一样:取有人在运动的那个', () {
    expect(
      of([
        [online('me'), online('a')],
        [online('me'), exercising('b')],
        [online('me'), online('c')],
      ]),
      const RoomCompany(othersActive: 1, othersExercising: true),
    );
  });

  test('同一个人多端在线只算一个人,任一端在运动就算在运动', () {
    expect(
      of([
        [online('me'), online('a'), exercising('a')],
      ]),
      const RoomCompany(othersActive: 1, othersExercising: true),
    );
  });

  test('被自己屏蔽的人不算', () {
    expect(
      of(
        [
          [online('me'), exercising('blocked'), online('a')],
        ],
        blocked: {'blocked'},
      ),
      const RoomCompany(othersActive: 1, othersExercising: false),
    );
  });

  test('屏蔽名单还没读到:谁都不算(和房间页一样只看得到自己)', () {
    expect(
      of([
        [online('me'), exercising('a')],
      ], blocked: null),
      RoomCompany.none,
    );
  });
}
