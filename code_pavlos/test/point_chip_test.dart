import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/point_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  // Κείμενα, χρώματα και πλάτη από τις οθόνες 03, 07 και 04 του Figma.
  for (final (points, text, color, width) in [
    (10, '+10 πόντοι', AppColors.primaryDark, 99.0),
    (20, '+20 πόντοι', AppColors.primaryDark, 100.0),
    (0, '0 πόντοι', AppColors.unhealthy, 83.0),
  ]) {
    testWidgets('$points πόντοι: "$text"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: Center(child: PointChip(points: points))),
        ),
      );

      expect(find.text(text), findsOneWidget);
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(PointChip),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).color, color);

      final size = tester.getSize(find.byType(PointChip));
      expect(size.width, closeTo(width, 1));
      expect(size.height, closeTo(25, 1));
    });
  }
}
