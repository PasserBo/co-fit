import 'package:flutter/material.dart';

import '../../../../core/theme/cofit_avatar_colors.dart';
import '../../../../core/theme/cofit_colors.dart';
import '../../../../core/theme/cofit_dimens.dart';
import '../../domain/room_week_view.dart';

/// 房间顶部的本周灯串(change add-room-weekly-goal;无定稿设计,种子版本)。
/// 一根垂下来的线上挂着这一段要凑的灯泡:亮了的是点灯人的身体色,没亮的是空心的;
/// 右端的小点 = 一共几段、亮了几段。纯展示。
///
/// 多亮一个灯泡时,最新的那个跳一下;关了动效就直接亮。
class WeekGarland extends StatelessWidget {
  const WeekGarland({
    required this.view,
    required this.semanticLabel,
    this.onTap,
    super.key,
  });

  final GarlandView view;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CoFitColors>()!;
    final animate = !MediaQuery.disableAnimationsOf(context);
    final lit = view.litColorKeys.length;

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: CoFitDimens.sizeMinTapTarget,
          ),
          child: Row(
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  // 亮的个数变了就从头播一次。
                  key: ValueKey('garland_$lit'),
                  tween: Tween(begin: 0, end: 1),
                  duration: animate && lit > 0
                      ? CoFitMotion.goalReachedPulse
                      : Duration.zero,
                  builder: (context, t, _) => CustomPaint(
                    size: const Size.fromHeight(CoFitDimens.sizeGarlandHeight),
                    painter: _GarlandPainter(
                      slots: view.slots,
                      lit: [
                        for (final key in view.litColorKeys)
                          key == null
                              ? colors.textTertiary
                              : CoFitAvatarColors.of(key),
                      ],
                      wire: colors.borderStrong,
                      empty: colors.textTertiary,
                      pulse: t,
                    ),
                  ),
                ),
              ),
              if (view.segmentCount > 0) ...[
                const SizedBox(width: CoFitDimens.spacingSm),
                for (var i = 0; i < view.segmentCount; i++)
                  Container(
                    key: ValueKey('garland_pip_$i'),
                    width: CoFitDimens.sizeGarlandPip,
                    height: CoFitDimens.sizeGarlandPip,
                    margin: const EdgeInsets.only(left: CoFitDimens.spacingXs),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < view.litSegments
                          ? colors.statusPaused
                          : Colors.transparent,
                      border: Border.all(
                        color: i < view.litSegments
                            ? colors.statusPaused
                            : colors.borderStrong,
                        width: CoFitDimens.borderWidthHairline,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GarlandPainter extends CustomPainter {
  _GarlandPainter({
    required this.slots,
    required this.lit,
    required this.wire,
    required this.empty,
    required this.pulse,
  });

  final int slots;
  final List<Color> lit;
  final Color wire;
  final Color empty;

  /// 0 → 1:最新亮的那个灯泡跳一下的进度。
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = CoFitDimens.sizeGarlandBulb / 2;
    const sag = CoFitDimens.sizeGarlandSag;
    final top = radius;
    // 线:两端固定,中间垂下去(二次曲线,控制点在中间下方)。
    double yAt(double x) {
      final u = size.width == 0 ? 0.0 : x / size.width;
      return top + sag * 4 * u * (1 - u);
    }

    final path = Path()..moveTo(0, top);
    path.quadraticBezierTo(size.width / 2, top + sag * 2, size.width, top);
    canvas.drawPath(
      path,
      Paint()
        ..color = wire
        ..style = PaintingStyle.stroke
        ..strokeWidth = CoFitDimens.borderWidthHairline,
    );

    for (var i = 0; i < slots; i++) {
      final x = size.width * (i + 0.5) / slots;
      final center = Offset(x, yAt(x) + radius);
      if (i < lit.length) {
        final newest = i == lit.length - 1;
        // 跳一下:先放大再回到原大。
        final scale = newest
            ? 1 + CoFitDecor.garlandPulseScale * (1 - (2 * pulse - 1).abs())
            : 1.0;
        canvas.drawCircle(
          center,
          radius * CoFitDecor.garlandGlowScale,
          Paint()..color = lit[i].withValues(alpha: CoFitOpacities.glow),
        );
        canvas.drawCircle(center, radius * scale, Paint()..color = lit[i]);
      } else {
        canvas.drawCircle(
          center,
          radius - CoFitDimens.borderWidthHairline / 2,
          Paint()
            ..color = empty
            ..style = PaintingStyle.stroke
            ..strokeWidth = CoFitDimens.borderWidthHairline,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GarlandPainter old) =>
      old.slots != slots ||
      old.pulse != pulse ||
      old.wire != wire ||
      old.empty != empty ||
      old.lit.length != lit.length ||
      Iterable<int>.generate(lit.length).any((i) => old.lit[i] != lit[i]);
}
