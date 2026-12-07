/// 邀请网页链接的域名(change add-invite-landing,design.md §2)。
///
/// 「生成用哪个域名」和「认哪些域名」分开:
/// - 生成只有一处([shareHost]),可以由远程参数 `invite_link_host` 切换;
/// - 识别认一张清单([recognized])。
///
/// 以后换自有域名:先把新域名加进 [recognized] 和 `Runner.entitlements` 发一个版本,
/// 等它普及后再改远程参数(design.md §8)。`cofit-lmdyd.web.app` 永远不从清单里移除,
/// 任何时候分享出去的链接都一直能用。
abstract final class InviteLinkHosts {
  /// 首发用项目自带的托管地址(不买域名,用户 2026-12-05)。
  static const defaultShareHost = 'cofit-lmdyd.web.app';

  /// 本版本认的域名(全部小写)。必须和 `Runner.entitlements` 的 applinks 一致。
  static const recognized = {defaultShareHost};

  static bool isRecognized(String host) =>
      recognized.contains(host.trim().toLowerCase());

  /// 生成链接用的域名:远程值在本版本的清单里才用它,否则(空串、填错、
  /// 本版本还不认识的新域名)退回 [defaultShareHost]。这样生成出来的链接
  /// 一定是本版本关联过的域名,老版本也不会生成它不认识的域名。
  static String shareHost(String remote) {
    final host = remote.trim().toLowerCase();
    return isRecognized(host) ? host : defaultShareHost;
  }
}
