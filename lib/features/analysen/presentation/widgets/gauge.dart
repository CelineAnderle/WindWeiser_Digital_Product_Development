import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Halbkreis-Tacho: gefüllter Anteil [fraction] (0..1) in Dunkelgrün auf
/// hellem Track. [center] wird mittig darunter angezeigt.
class Gauge extends StatelessWidget {
  const Gauge({super.key, required this.fraction, required this.center});

  final double fraction;
  final Widget center;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(fraction.clamp(0.0, 1.0)),
      child: SizedBox(
        width: 220,
        height: 120,
        child: Align(
          alignment: const Alignment(0, 0.55),
          child: center,
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      (size.height - stroke) * 2,
    );
    final track = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.08)
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final value = Paint()
      ..color = AppColors.darkGreen
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, track);
    canvas.drawArc(rect, math.pi, math.pi * fraction, false, value);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
