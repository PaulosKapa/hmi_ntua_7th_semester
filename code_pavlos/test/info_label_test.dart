import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/info_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  // Κείμενα και πλάτη από τις οθόνες 01, 07 και 08 του Figma.
  for (final (text, width) in [
    ('ΣΤΑΔΙΟ 2 - 120/200 ΠΟΝΤΟΙ', 192.0),
    ('Σύνολο: 140 πόντοι', 133.0),
    ('ΣΤΑΔΙΟ 2 - 140/200 ΠΟΝΤΟΙ', 193.0),
  ]) {
    testWidgets('"$text"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: Center(child: InfoLabel(text))),
        ),
      );

      final style = tester.widget<Text>(find.text(text)).style!;
      expect(style.color, AppColors.primaryDark);
      expect(style.fontSize, 14);
      expect(style.fontWeight, FontWeight.w500);

      final size = tester.getSize(find.byType(InfoLabel));
      expect(size.width, closeTo(width, 1.1));
      expect(size.height, closeTo(17, 1));
    });
  }
}
