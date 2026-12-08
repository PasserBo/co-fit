/// 打开系统分享面板分享邀请文字。
abstract interface class InviteSharer {
  /// 面板关上后返回:选了分享对象 → true;取消 → false;系统不告诉结果 → null。
  Future<bool?> share(String text);
}
