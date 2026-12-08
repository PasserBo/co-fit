import 'entity/invite_link_entity.dart';
import 'invite_link_hosts.dart';

/// 邀请链接格式(拼装与解析的单一事实源,change add-invite-landing design.md §2):
///
/// | | 格式 | |
/// |---|---|---|
/// | 网页链接 | `https://<host>/r/<roomId>?h=<shareLinkHash>` | 现在分享出去的都是它 |
/// | App 专用链接(旧) | `cofit://room/<roomId>?h=<shareLinkHash>` | 不再生成;**永远可解析** |
///
/// host 见 [InviteLinkHosts]。h 是「知道链接才能加入」的社交礼仪门槛,不是安全边界——
/// rules 层任何登录用户仍可对已知 roomId 自加入,本期接受。
abstract final class InviteLinkFormat {
  /// 旧的 App 专用链接:`cofit://room/<roomId>`。
  static const appScheme = 'cofit';
  static const appHost = 'room';

  /// 网页链接的路径前缀:`/r/<roomId>`。关联域名只匹配 `/r/*`。
  static const webPathPrefix = 'r';
  static const hashParam = 'h';

  /// 分享用的网页链接。[host] 由调用方按远程参数取([InviteLinkHosts.shareHost])。
  static Uri build({
    required String roomId,
    required String hash,
    String host = InviteLinkHosts.defaultShareHost,
  }) {
    return Uri(
      scheme: 'https',
      host: host,
      pathSegments: [webPathPrefix, roomId],
      queryParameters: {hashParam: hash},
    );
  }

  /// 认两种:旧的 `cofit://room/<id>?h=…`,和清单里的域名下的
  /// `https://<host>/r/<id>?h=…`(也认 `http`、末尾多一个 `/`、多余的查询参数)。
  /// 不是邀请链接、清单外的域名、字段缺失都返回 null。
  static InviteLinkEntity? tryParse(Uri uri) {
    final String? roomId;
    switch (uri.scheme.toLowerCase()) {
      case appScheme:
        if (uri.host != appHost || uri.pathSegments.length != 1) {
          return null;
        }
        roomId = uri.pathSegments.first;
      case 'https' || 'http':
        if (!InviteLinkHosts.isRecognized(uri.host)) {
          return null;
        }
        roomId = _webRoomId(uri.pathSegments);
      default:
        return null;
    }
    return _entity(roomId, uri.queryParameters[hashParam]);
  }

  /// 这条链接是哪种写法(只看 scheme;是不是有效的邀请由 [tryParse] 判断)。
  static InviteLinkKind kindOf(Uri uri) => uri.scheme.toLowerCase() == appScheme
      ? InviteLinkKind.scheme
      : InviteLinkKind.web;

  /// 从一段文字(粘贴进来的分享文案等)里找出第一个有效的邀请链接;没有返回 null。
  /// 链接前后可以紧挨着中文、日文或标点;没写 `https://` 的网页链接也认。
  static InviteLinkEntity? findInText(String text) {
    for (final match in _candidates.allMatches(text)) {
      var candidate = match.group(0)!.replaceFirst(_trailingPunctuation, '');
      if (!candidate.contains('://')) {
        candidate = 'https://$candidate';
      }
      final uri = Uri.tryParse(candidate);
      final invite = uri == null ? null : tryParse(uri);
      if (invite != null) {
        return invite;
      }
    }
    return null;
  }

  /// `['r', id]` 或 `['r', id, '']`(末尾多一个 `/`)→ id;其余 → null。
  static String? _webRoomId(List<String> segments) {
    final trimmed = segments.length == 3 && segments.last.isEmpty
        ? segments.sublist(0, 2)
        : segments;
    if (trimmed.length != 2 || trimmed.first != webPathPrefix) {
      return null;
    }
    return trimmed.last;
  }

  static InviteLinkEntity? _entity(String? rawRoomId, String? rawHash) {
    final roomId = (rawRoomId ?? '').trim();
    final hash = (rawHash ?? '').trim();
    if (roomId.isEmpty || hash.isEmpty) {
      return null;
    }
    return InviteLinkEntity(roomId: roomId, hash: hash);
  }

  /// 链接里可能出现的字符(URL 允许的 ASCII)。中文、日文、全角标点、空白都不在里面,
  /// 所以链接前后紧挨着的文字不会被吞进来。
  static const _urlChars = r"[A-Za-z0-9\-._~:/?#\[\]@!$&'()*+,;=%]+";

  static final _candidates = RegExp(
    '(?:$appScheme://$appHost/$_urlChars)|'
    '(?:(?:https?://)?(?:${InviteLinkHosts.recognized.map(RegExp.escape).join('|')})'
    '/$webPathPrefix/$_urlChars)',
    caseSensitive: false,
  );

  /// 句末的 ASCII 标点(`…?h=abc.`、`(https://…)`)不属于链接。
  static final _trailingPunctuation = RegExp(r"""[.,;:!?)\]'"]+$""");
}

/// 邀请链接的两种写法:旧的 `cofit://room/…` 与网页链接 `https://<host>/r/…`。
enum InviteLinkKind { scheme, web }

/// 从系统收到的一条邀请链接:解析结果 + 写法(写法只给统计用)。
typedef ReceivedInviteLink = ({InviteLinkEntity invite, InviteLinkKind kind});
