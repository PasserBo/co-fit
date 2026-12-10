import '../../../core/l10n/l10n.dart';
import '../../cheer/domain/cheer_emoji.dart';
import '../../sweat/presentation/gift_texts.dart';
import '../domain/entity/inbox_item.dart';

/// 「你不在时」里一条记录的一句话。[name] 是对方现在的昵称;读不到(已注销)为 null,
/// 写成「有人」。
String inboxLineText(AppLocalizations l10n, InboxItem item, String? name) {
  final who = name == null || name.trim().isEmpty
      ? l10n.inboxSomeone
      : name.trim();
  switch (item.type) {
    case InboxItemTypes.follow:
      final card = item.cardName;
      return card == null || card.isEmpty
          ? l10n.inboxFollow(who)
          : l10n.inboxFollowCard(who, card);
    case InboxItemTypes.gift:
      return l10n.giftInboxLine(who, giftGlyph(item.giftKey));
    case InboxItemTypes.cheer:
    default:
      return l10n.inboxCheer(who, CheerEmojis.of(item.emoji).glyph);
  }
}
