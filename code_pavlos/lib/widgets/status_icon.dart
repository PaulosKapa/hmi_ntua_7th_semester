import 'package:flutter/material.dart';

/// Τα εικονίδια των components NFC Indicator και Stage Row.
enum StatusIconShape { check, close, waves, star }

class StatusIcon extends StatelessWidget {
  const StatusIcon(
    this.shape, {
    super.key,
    required this.color,
    this.size = _designSize,
  });

  final StatusIconShape shape;
  final Color color;

  /// 48 στο NFC Indicator, 24 στο Stage Row.
  final double size;

  /// Τα σχήματα είναι σχεδιασμένα σε πλαίσιο 48×48.
  static const double _designSize = 48;

  @override
  Widget build(BuildContext context) {
    final icon = CustomPaint(
      size: Size.square(size),
      painter: _StatusIconPainter(shape, color),
    );
    // Τα κύματα κοιτούν δεξιά: στροφή 90° όπως στο component.
    return shape == StatusIconShape.waves
        ? RotatedBox(quarterTurns: 1, child: icon)
        : icon;
  }
}

class _StatusIconPainter extends CustomPainter {
  const _StatusIconPainter(this.shape, this.color);

  final StatusIconShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = switch (shape) {
      StatusIconShape.check => _check,
      StatusIconShape.close => _close,
      StatusIconShape.waves => _waves,
      StatusIconShape.star => _star,
    };
    canvas.scale(size.width / StatusIcon._designSize);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StatusIconPainter oldDelegate) =>
      oldDelegate.shape != shape || oldDelegate.color != color;

  static final Path _check = Path()
    ..moveTo(19.1, 36)
    ..lineTo(7.7, 24.6)
    ..lineTo(10.55, 21.75)
    ..lineTo(19.1, 30.3)
    ..lineTo(37.45, 11.95)
    ..lineTo(40.3, 14.8)
    ..lineTo(19.1, 36)
    ..close();

  static final Path _close = Path()
    ..moveTo(12.8, 38)
    ..lineTo(10, 35.2)
    ..lineTo(21.2, 24)
    ..lineTo(10, 12.8)
    ..lineTo(12.8, 10)
    ..lineTo(24, 21.2)
    ..lineTo(35.2, 10)
    ..lineTo(38, 12.8)
    ..lineTo(26.8, 24)
    ..lineTo(38, 35.2)
    ..lineTo(35.2, 38)
    ..lineTo(24, 26.8)
    ..lineTo(12.8, 38)
    ..close();

  static final Path _waves = Path()
    ..moveTo(24, 42)
    ..cubicTo(22.6, 42, 21.42, 41.52, 20.45, 40.55)
    ..cubicTo(19.48, 39.58, 19, 38.4, 19, 37)
    ..cubicTo(19, 35.6, 19.48, 34.42, 20.45, 33.45)
    ..cubicTo(21.42, 32.48, 22.6, 32, 24, 32)
    ..cubicTo(25.4, 32, 26.58, 32.48, 27.55, 33.45)
    ..cubicTo(28.52, 34.42, 29, 35.6, 29, 37)
    ..cubicTo(29, 38.4, 28.52, 39.58, 27.55, 40.55)
    ..cubicTo(26.58, 41.52, 25.4, 42, 24, 42)
    ..close()
    ..moveTo(12.7, 30.7)
    ..lineTo(8.5, 26.4)
    ..cubicTo(10.47, 24.43, 12.78, 22.88, 15.43, 21.73)
    ..cubicTo(18.07, 20.57, 20.93, 20, 24, 20)
    ..cubicTo(27.07, 20, 29.93, 20.58, 32.58, 21.75)
    ..cubicTo(35.23, 22.92, 37.53, 24.5, 39.5, 26.5)
    ..lineTo(35.3, 30.7)
    ..cubicTo(33.83, 29.23, 32.13, 28.08, 30.2, 27.25)
    ..cubicTo(28.27, 26.42, 26.2, 26, 24, 26)
    ..cubicTo(21.8, 26, 19.73, 26.42, 17.8, 27.25)
    ..cubicTo(15.87, 28.08, 14.17, 29.23, 12.7, 30.7)
    ..close()
    ..moveTo(4.2, 22.2)
    ..lineTo(0, 18)
    ..cubicTo(3.07, 14.87, 6.65, 12.42, 10.75, 10.65)
    ..cubicTo(14.85, 8.88, 19.27, 8, 24, 8)
    ..cubicTo(28.73, 8, 33.15, 8.88, 37.25, 10.65)
    ..cubicTo(41.35, 12.42, 44.93, 14.87, 48, 18)
    ..lineTo(43.8, 22.2)
    ..cubicTo(41.23, 19.63, 38.26, 17.62, 34.88, 16.18)
    ..cubicTo(31.49, 14.72, 27.87, 14, 24, 14)
    ..cubicTo(20.13, 14, 16.51, 14.72, 13.12, 16.18)
    ..cubicTo(9.74, 17.62, 6.77, 19.63, 4.2, 22.2)
    ..close();

  static final Path _star = Path()
    ..moveTo(11.65, 44)
    ..lineTo(14.9, 29.95)
    ..lineTo(4, 20.5)
    ..lineTo(18.4, 19.25)
    ..lineTo(24, 6)
    ..lineTo(29.6, 19.25)
    ..lineTo(44, 20.5)
    ..lineTo(33.1, 29.95)
    ..lineTo(36.35, 44)
    ..lineTo(24, 36.55)
    ..close();
}
