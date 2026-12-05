import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/entity/action_type.dart';
import 'action_type_style.dart';

/// 类型的「花色」:每个动作类型一个专属的小图形,像扑克牌的花色一样
/// 印在卡面左上角(力量 = 菱形,有氧 = 三角,核心 = 圆,柔韧 = 叶形)。
///
/// 颜色取该类型的语义色;图形是 seed v1,待设计定稿后只换 [_SuitPainter] 里的路径。
class ActionSuitMark extends StatelessWidget {
  const ActionSuitMark({
    required this.type,
    this.size = CoFitDimens.sizeCardSuit,
    super.key,
  });

  final ActionType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    return CustomPaint(
      size: Size.square(size),
      painter: _SuitPainter(type: type, color: type.mainOf(colors)),
    );
  }
}

class _SuitPainter extends CustomPainter {
  const _SuitPainter({required this.type, required this.color});

  final ActionType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;
    switch (type) {
      case ActionType.strength:
        canvas.drawPath(
          Path()
            ..moveTo(w / 2, 0)
            ..lineTo(w, h / 2)
            ..lineTo(w / 2, h)
            ..lineTo(0, h / 2)
            ..close(),
          paint,
        );
      case ActionType.cardio:
        canvas.drawPath(
          Path()
            ..moveTo(w / 2, 0)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close(),
          paint,
        );
      case ActionType.core:
        canvas.drawOval(Offset.zero & size, paint);
      case ActionType.flexibility:
        canvas.drawPath(
          Path()
            ..moveTo(0, h)
            ..quadraticBezierTo(0, 0, w, 0)
            ..quadraticBezierTo(w, h, 0, h)
            ..close(),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_SuitPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}
