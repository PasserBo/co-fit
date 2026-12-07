import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/app_notice.dart';
import '../../provider/app_update_providers.dart';
import '../widget/app_notice_bar.dart';

/// 公告按界面语言选正文;这种语言没有就英文,英文也没有 → null(不显示)。
String? appNoticeTextFor(BuildContext context, AppNotice? notice) {
  if (notice == null) {
    return null;
  }
  return notice.textFor(AppLocale.tag(Localizations.localeOf(context)));
}

/// 房间页(含空状态)的公告条:「查看详情」在浏览器里打开,关闭后这台设备上不再出现
/// (spec `app-update-and-notice`:房间页的公告)。调用方先用 [appNoticeTextFor]
/// 判断有没有要显示的正文,没有就不放这个组件(免得留出空隙)。
class AppNoticeBannerView extends ConsumerWidget {
  const AppNoticeBannerView({
    required this.notice,
    required this.text,
    super.key,
  });

  final AppNotice notice;
  final String text;

  Future<void> _openDetails(BuildContext context, Uri url) async {
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('app_notice: open details failed $error');
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.l10n.appNoticeOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = notice.url;
    return AppNoticeBar(
      key: ValueKey('app_notice_${notice.id}'),
      text: text,
      onDetails: url == null ? null : () => _openDetails(context, url),
      onDismiss: () =>
          ref.read(dismissedNoticeIdsProvider.notifier).dismiss(notice.id),
    );
  }
}
