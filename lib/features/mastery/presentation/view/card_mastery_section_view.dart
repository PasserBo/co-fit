import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/mastery_providers.dart';
import '../widget/card_mastery_section.dart';

/// 卡片详情里的「我和这张卡」:读这张卡的次数与档位。
/// 每张卡的次数还没读到时不出现(不挡详情的其余部分)。
class CardMasterySectionView extends ConsumerWidget {
  const CardMasterySectionView({required this.cardId, super.key});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mastery = ref.watch(masteryByCardProvider);
    if (mastery == null) {
      return const SizedBox.shrink();
    }
    final stat = ref.watch(cardStatProvider(cardId));
    return CardMasterySection(
      key: const ValueKey('card_detail_mastery'),
      status: mastery[cardId],
      firstAt: stat?.firstAt,
      togetherCount: stat?.together ?? 0,
    );
  }
}
