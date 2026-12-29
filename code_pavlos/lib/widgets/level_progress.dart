import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Το component Level Progress: δαχτυλίδι προόδου προς το επόμενο στάδιο.
/// Στις οθόνες 01 και 08 έχει στο κέντρο του το avatar.
class LevelProgress extends StatelessWidget {
  const LevelProgress({super.key, required this.progress, this.child});

  /// Από 0 (άδειο) έως 1 (γεμάτο).
  final double progress;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return Semantics(
      label: 'Πρόοδος',
      value: '${(value * 100).round()}%',
      child: SizedBox.square(
        dimension: 200,
        child: CustomPaint(
          painter: _RingPainter(value),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress);

  final double progress;

  static const double _thickness = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_thickness / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _thickness;

    canvas.drawOval(rect, paint..color = AppColors.surface);
    // Ξεκινά από πάνω και προχωρά δεξιόστροφα.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      paint..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
