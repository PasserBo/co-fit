// Firestore 文档: users/{uid}/stats/wallet(汗滴里不是靠做卡得来的部分,只有服务端写)。
// 设计见 docs/spec/changes/add-sweat-drops/design.md §2。

/// 汗滴钱包:房间奖励加进来的、花掉的。做卡挣的在个人运动汇总里(`sweatEarned`)。
class SweatWallet {
  const SweatWallet({this.bonus = 0, this.spent = 0});

  static const empty = SweatWallet();

  /// 房间的本周灯串点亮各段时得到的。
  final int bonus;

  /// 花掉的(小礼物)。
  final int spent;

  /// 文档不存在 → 空钱包;字段缺失或类型不对按 0。永不抛出。
  static SweatWallet fromMap(Map<String, dynamic>? source) {
    if (source == null) {
      return empty;
    }
    return SweatWallet(
      bonus: _count(source['bonus']),
      spent: _count(source['spent']),
    );
  }

  static int _count(Object? value) =>
      value is num && value >= 0 ? value.toInt() : 0;

  @override
  bool operator ==(Object other) =>
      other is SweatWallet && other.bonus == bonus && other.spent == spent;

  @override
  int get hashCode => Object.hash(bonus, spent);
}

/// 汗滴余额 = 做卡挣的 + 房间奖励 − 花掉的;不会小于 0(与服务端同一条算式)。
int sweatBalanceOf({required int earned, required SweatWallet wallet}) {
  final balance = earned + wallet.bonus - wallet.spent;
  return balance < 0 ? 0 : balance;
}
