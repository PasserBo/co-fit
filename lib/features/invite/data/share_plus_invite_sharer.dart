import 'package:share_plus/share_plus.dart';

import '../domain/invite_sharer.dart';

class SharePlusInviteSharer implements InviteSharer {
  const SharePlusInviteSharer();

  @override
  Future<bool?> share(String text) async {
    final result = await SharePlus.instance.share(ShareParams(text: text));
    return switch (result.status) {
      ShareResultStatus.success => true,
      ShareResultStatus.dismissed => false,
      ShareResultStatus.unavailable => null,
    };
  }
}
