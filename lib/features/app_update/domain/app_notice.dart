import 'dart:convert';

/// 开发者发布的一条公告(远程设置 `app_notice`,JSON 字符串)。
///
/// 形状:`{"id": "2026-12-20-sync", "text": {"en": "...", "zh-Hans": "..."},
/// "url": "https://..."}`。`text` 的键是 `AppLocale.tag` 的语言键;
/// `url` 可选,只认 https。
class AppNotice {
  const AppNotice({required this.id, required this.texts, this.url});

  /// 用来记「这条关掉了」;换一条公告就换一个 id。
  final String id;

  /// 语言键 → 正文。
  final Map<String, String> texts;

  /// 「查看详情」打开的网页;没有就不显示这个按钮。
  final Uri? url;

  /// 当前语言没有时退回的语言。
  static const fallbackLanguage = 'en';

  /// 解析远程设置;空串、不是 JSON、没有 id、一种语言的正文都没有 → null(= 没有公告)。
  static AppNotice? parse(String raw) {
    if (raw.trim().isEmpty) {
      return null;
    }
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map) {
      return null;
    }
    final id = decoded['id'];
    if (id is! String || id.trim().isEmpty) {
      return null;
    }
    final rawTexts = decoded['text'];
    final texts = <String, String>{};
    if (rawTexts is Map) {
      for (final entry in rawTexts.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is String && value.trim().isNotEmpty) {
          texts[key] = value.trim();
        }
      }
    }
    if (texts.isEmpty) {
      return null;
    }
    return AppNotice(
      id: id.trim(),
      texts: texts,
      url: _httpsUrl(decoded['url']),
    );
  }

  /// 给这种语言看的正文:有就用,没有退回英文,英文也没有 → null(不显示)。
  String? textFor(String languageTag) =>
      texts[languageTag] ?? texts[fallbackLanguage];

  static Uri? _httpsUrl(Object? value) {
    if (value is! String) {
      return null;
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return null;
    }
    return uri;
  }
}
