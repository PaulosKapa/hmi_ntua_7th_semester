import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Το component Icon/Lock: λουκέτο 24×24 για τα κλειδωμένα στάδια.
class LockIcon extends StatelessWidget {
  const LockIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Κλειδωμένο',
      child: const CustomPaint(
        size: Size.square(24),
        painter: _LockPainter(),
      ),
    );
  }
}

/// Ζωγραφίζει το σχήμα Lock του Figma (16×19,5 στη θέση 4, 2,5).
class _LockPainter extends CustomPainter {
  const _LockPainter();

  static final Path _path = Path()
    ..fillType = PathFillType.evenOdd
    // Σώμα και εξωτερικό του κρίκου.
    ..moveTo(8, 0)
    ..cubicTo(8.79, 0, 9.57, 0.19, 10.3, 0.57)
    ..cubicTo(11.02, 0.95, 11.69, 1.5, 12.24, 2.2)
    ..cubicTo(12.8, 2.89, 13.24, 3.72, 13.54, 4.63)
    ..cubicTo(13.8, 5.42, 13.95, 6.25, 13.99, 7.1)
    ..lineTo(14, 7.1)
    ..lineTo(14, 8.55)
    ..cubicTo(15.14, 8.78, 16, 9.79, 16, 11)
    ..lineTo(16, 17)
    ..cubicTo(16, 18.38, 14.88, 19.5, 13.5, 19.5)
    ..lineTo(2.5, 19.5)
    ..cubicTo(1.12, 19.5, 0, 18.38, 0, 17)
    ..lineTo(0, 11)
    ..cubicTo(0, 9.79, 0.86, 8.78, 2, 8.55)
    ..lineTo(2, 7.1)
    ..lineTo(2.01, 7.1)
    ..cubicTo(2.05, 6.25, 2.2, 5.42, 2.46, 4.63)
    ..cubicTo(2.76, 3.72, 3.2, 2.89, 3.76, 2.2)
    ..cubicTo(4.31, 1.5, 4.98, 0.95, 5.7, 0.57)
    ..cubicTo(6.43, 0.19, 7.21, 0, 8, 0)
    ..close()
    // Κλειδαρότρυπα.
    ..moveTo(8, 11.7)
    ..cubicTo(7.06, 11.7, 6.3, 12.46, 6.3, 13.4)
    ..cubicTo(6.3, 14.05, 6.66, 14.61, 7.2, 14.9)
    ..lineTo(7.2, 16.5)
    ..cubicTo(7.2, 16.94, 7.56, 17.3, 8, 17.3)
    ..cubicTo(8.44, 17.3, 8.8, 16.94, 8.8, 16.5)
    ..lineTo(8.8, 14.9)
    ..lineTo(8.8, 14.9)
    ..cubicTo(9.33, 14.61, 9.7, 14.05, 9.7, 13.4)
    ..cubicTo(9.7, 12.46, 8.94, 11.7, 8, 11.7)
    ..close()
    // Άνοιγμα του κρίκου.
    ..moveTo(8, 2.85)
    ..cubicTo(7.51, 2.85, 7.03, 2.97, 6.58, 3.2)
    ..cubicTo(6.12, 3.44, 5.71, 3.78, 5.37, 4.21)
    ..cubicTo(5.02, 4.64, 4.75, 5.16, 4.56, 5.72)
    ..cubicTo(4.42, 6.16, 4.33, 6.63, 4.29, 7.1)
    ..lineTo(4.3, 7.1)
    ..lineTo(4.3, 8.5)
    ..lineTo(11.7, 8.5)
    ..lineTo(11.7, 7.1)
    ..lineTo(11.71, 7.1)
    ..cubicTo(11.67, 6.63, 11.58, 6.16, 11.44, 5.72)
    ..cubicTo(11.25, 5.16, 10.98, 4.64, 10.63, 4.21)
    ..cubicTo(10.29, 3.78, 9.88, 3.44, 9.42, 3.2)
    ..cubicTo(8.97, 2.97, 8.49, 2.85, 8, 2.85)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _path.shift(const Offset(4, 2.5)),
      Paint()..color = AppColors.textMuted,
    );
  }

  @override
  bool shouldRepaint(_LockPainter oldDelegate) => false;
}
