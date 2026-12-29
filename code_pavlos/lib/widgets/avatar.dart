import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/stage.dart';
import '../theme/app_colors.dart';

/// Το component Avatar: ο χαρακτήρας στο [stage] του χρήστη.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.stage, this.size = 120});

  final Stage stage;

  /// 140 στις οθόνες 01 και 08, 48 στη λίστα σταδίων.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Χαρακτήρας: ${stage.title}',
      child: CustomPaint(
        size: Size.square(size),
        painter: _AvatarPainter(stage),
      ),
    );
  }
}

/// Τα σχήματα είναι σχεδιασμένα σε πλαίσιο 120×120. Όπως στο Figma, με το
/// μέγεθος αλλάζουν θέσεις και διαστάσεις, ενώ το πάχος του περιγράμματος και
/// οι ακτίνες των σχημάτων μένουν σταθερά. Το πλαίσιο είναι πάντα κύκλος.
class _AvatarPainter extends CustomPainter {
  const _AvatarPainter(this.stage);

  final Stage stage;

  static const double _designSize = 120;
  static const double _borderWidth = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    final scale = size.width / _designSize;

    canvas.drawRRect(frame, Paint()..color = AppColors.background);

    canvas.save();
    canvas.clipRRect(frame);
    canvas.scale(scale);
    for (final shape in _shapes[stage]!) {
      shape.paint(canvas, scale);
    }
    canvas.restore();

    canvas.drawDRRect(
      frame,
      frame.deflate(_borderWidth),
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_AvatarPainter oldDelegate) => oldDelegate.stage != stage;
}

/// Ένα σχήμα του χαρακτήρα. Το (x, y) είναι η πάνω αριστερή γωνία του και το
/// [degrees] η περιστροφή γύρω από αυτή.
abstract class _Shape {
  const _Shape(this.color, this.x, this.y, this.w, this.h, [this.degrees = 0]);

  final Color color;
  final double x, y, w, h, degrees;

  Rect get rect => Rect.fromLTWH(0, 0, w, h);

  void paint(Canvas canvas, double scale) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(degrees * math.pi / 180);
    draw(canvas, Paint()..color = color, scale);
    canvas.restore();
  }

  void draw(Canvas canvas, Paint paint, double scale);
}

class _Oval extends _Shape {
  const _Oval(super.color, super.x, super.y, super.w, super.h, [super.degrees]);

  @override
  void draw(Canvas canvas, Paint paint, double scale) =>
      canvas.drawOval(rect, paint);
}

class _Box extends _Shape {
  const _Box(super.color, this.radius, super.x, super.y, super.w, super.h,
      [super.degrees]);

  final double radius;

  @override
  void draw(Canvas canvas, Paint paint, double scale) {
    // Η διαίρεση κρατά την ακτίνα ίδια στην οθόνη, σε κάθε μέγεθος.
    final corner = Radius.circular(radius / scale);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, corner).scaleRadii(), paint);
  }
}

/// Χαμόγελο: τμήμα δακτυλίου μέσα σε έλλειψη.
class _Smile extends _Shape {
  const _Smile(super.color, super.x, super.y, super.w, super.h);

  static const double _start = 0.377;
  static const double _sweep = 2.3876;
  static const double _innerRatio = 0.62;

  @override
  void draw(Canvas canvas, Paint paint, double scale) {
    final inner = Rect.fromCenter(
      center: rect.center,
      width: w * _innerRatio,
      height: h * _innerRatio,
    );
    canvas.drawPath(
      Path()
        ..arcTo(rect, _start, _sweep, true)
        ..arcTo(inner, _start + _sweep, -_sweep, false)
        ..close(),
      paint,
    );
  }
}

const Color _skin = AppColors.primary;
const Color _dark = AppColors.primaryDark;
const Color _leaf = AppColors.healthy;
const Color _shade = AppColors.healthyContainer;

const Map<Stage, List<_Shape>> _shapes = {
  Stage.beginner: [
    // Φύλλα
    _Oval(_leaf, 34.121, 34.786, 10, 22, -55),
    _Oval(_leaf, 51.846, 24.083, 10, 22, -18),
    _Oval(_leaf, 80.143, 26.595, 10, 22, 55),
    // Πόδια
    _Box(_skin, 3.5, 49, 92, 7, 14),
    _Box(_skin, 3.5, 64, 92, 7, 14),
    _Oval(_dark, 46, 102, 13, 6),
    _Oval(_dark, 61, 102, 13, 6),
    // Χέρια
    _Box(_skin, 3, 33.56, 61.638, 6, 24, 12),
    _Box(_skin, 3, 80.571, 62.886, 6, 24, -12),
    // Σώμα
    _Box(_skin, 18, 42, 40, 36, 54),
    _Oval(_skin, 37, 62, 46, 34),
    _Box(_shade, 1, 52, 72, 2, 16),
    _Box(_shade, 1, 66, 72, 2, 16),
    // Πρόσωπο
    _Box(_dark, 1.25, 50, 54, 8, 2.5),
    _Box(_dark, 1.25, 62, 54, 8, 2.5),
    _Box(_dark, 1, 56, 64, 8, 2),
  ],
  Stage.active: [
    // Φύλλα
    _Oval(_leaf, 42.82, 25.144, 10, 22, -25),
    _Oval(_leaf, 55, 15, 10, 24),
    _Oval(_leaf, 68.117, 20.918, 10, 22, 25),
    // Πόδια
    _Box(_skin, 3.5, 49, 92, 7, 14),
    _Box(_skin, 3.5, 64, 92, 7, 14),
    _Oval(_dark, 46, 102, 13, 6),
    _Oval(_dark, 61, 102, 13, 6),
    // Χέρια
    _Box(_skin, 3, 37.375, 57.758, 6, 26, 6),
    _Box(_skin, 3, 76.658, 58.385, 6, 26, -6),
    // Σώμα
    _Box(_skin, 16, 44, 38, 32, 56),
    _Oval(_skin, 41, 66, 38, 26),
    _Box(_shade, 1, 53, 70, 2, 18),
    _Box(_shade, 1, 65, 70, 2, 18),
    // Πρόσωπο
    _Oval(_dark, 52, 52, 5, 5),
    _Oval(_dark, 63, 52, 5, 5),
    _Smile(_dark, 55, 57, 10, 8),
  ],
  Stage.athletic: [
    // Φύλλα
    _Oval(_leaf, 40.01, 21.987, 11, 24, -28),
    _Oval(_leaf, 54, 10, 12, 27),
    _Oval(_leaf, 70.277, 16.823, 11, 24, 28),
    // Πόδια
    _Box(_skin, 3.5, 49, 92, 7, 14),
    _Box(_skin, 3.5, 64, 92, 7, 14),
    _Oval(_dark, 46, 102, 13, 6),
    _Oval(_dark, 61, 102, 13, 6),
    // Σώμα
    _Box(_skin, 15, 45, 34, 30, 60),
    _Box(_shade, 1, 53, 68, 2, 20),
    _Box(_shade, 1, 65, 68, 2, 20),
    // Πρόσωπο
    _Oval(_dark, 52, 48, 5, 5),
    _Oval(_dark, 63, 48, 5, 5),
    _Smile(_dark, 54, 53, 12, 9),
    // Αριστερό χέρι
    _Box(_skin, 3.5, 30, 50, 17, 7),
    _Box(_skin, 3.5, 29, 34, 7, 20),
    _Oval(_shade, 33, 45, 10, 8),
    _Oval(_skin, 28, 29, 9, 9),
    // Δεξί χέρι
    _Box(_skin, 3.5, 73, 50, 17, 7),
    _Box(_skin, 3.5, 84, 34, 7, 20),
    _Oval(_shade, 77, 45, 10, 8),
    _Oval(_skin, 83, 29, 9, 9),
  ],
  Stage.champion: [
    // Φύλλα
    _Oval(_leaf, 28.772, 30.5, 11, 24, -50),
    _Oval(_leaf, 39.021, 16.542, 11, 26, -25),
    _Oval(_leaf, 54, 7, 12, 28),
    _Oval(_leaf, 71.009, 11.894, 11, 26, 25),
    _Oval(_leaf, 84.157, 22.073, 11, 24, 50),
    // Πόδια
    _Box(_skin, 4, 48, 90, 8, 16),
    _Box(_skin, 4, 64, 90, 8, 16),
    _Oval(_dark, 45, 102, 14, 6),
    _Oval(_dark, 61, 102, 14, 6),
    // Σώμα
    _Box(_skin, 14, 46, 34, 28, 58),
    _Oval(_skin, 38, 36, 44, 22),
    // Κοιλιακοί
    _Box(_shade, 2, 53, 64, 6, 5),
    _Box(_shade, 2, 61, 64, 6, 5),
    _Box(_shade, 2, 53, 71, 6, 5),
    _Box(_shade, 2, 61, 71, 6, 5),
    _Box(_shade, 2, 53, 78, 6, 5),
    _Box(_shade, 2, 61, 78, 6, 5),
    // Κορδέλα και πρόσωπο
    _Box(AppColors.unhealthy, 2, 45, 40, 30, 5),
    _Oval(_dark, 52, 48, 5, 5),
    _Oval(_dark, 63, 48, 5, 5),
    _Smile(_dark, 54, 53, 12, 9),
    // Αριστερό χέρι
    _Box(_skin, 4.5, 24, 48, 22, 9),
    _Box(_skin, 4.5, 22, 28, 9, 24),
    _Oval(_shade, 28, 40, 16, 13),
    _Oval(_skin, 20, 22, 12, 12),
    // Δεξί χέρι
    _Box(_skin, 4.5, 74, 48, 22, 9),
    _Box(_skin, 4.5, 89, 28, 9, 24),
    _Oval(_shade, 76, 40, 16, 13),
    _Oval(_skin, 88, 22, 12, 12),
  ],
};
