import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// App Store 里 CoFit 的页面(数字 id 来自 App Store Connect)。
/// 「去更新」只认这一个地址;iOS 上 https 的 apps.apple.com 链接会直接打开 App Store。
abstract final class AppStoreLink {
  static final cofit = Uri.parse('https://apps.apple.com/app/id6830678977');

  /// 打开 App Store;打不开(或抛错)返回 false,调用方提示用户手动去更新。
  static Future<bool> open() async {
    try {
      return await launchUrl(cofit, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('app_update: open App Store failed $error');
      return false;
    }
  }
}
