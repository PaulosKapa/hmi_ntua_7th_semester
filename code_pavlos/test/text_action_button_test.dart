import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/text_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    required TextActionButtonType type,
    VoidCallback? onPressed,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 380,
              child: TextActionButton(
                label: 'Δοκιμάστε ξανά',
                type: type,
                onPressed: onPressed ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color? background(WidgetTester tester) => tester
      .widget<Material>(
        find.descendant(
          of: find.byType(TextActionButton),
          matching: find.byType(Material),
        ),
      )
      .color;

  testWidgets('έχει ύψος 56 και πιάνει όλο το πλάτος', (tester) async {
    await pumpButton(tester, type: TextActionButtonType.primary);
    expect(tester.getSize(find.byType(FilledButton)), const Size(380, 56));
  });

  testWidgets('το πάτημα καλεί το onPressed μία φορά', (tester) async {
    var taps = 0;
    await pumpButton(
      tester,
      type: TextActionButtonType.primary,
      onPressed: () => taps++,
    );
    await tester.tap(find.text('Δοκιμάστε ξανά'));
    expect(taps, 1);
  });

  for (final (type, normal, pressed) in [
    (
      TextActionButtonType.primary,
      AppColors.primary,
      AppColors.buttonPressed,
    ),
    (
      TextActionButtonType.secondary,
      Colors.transparent,
      AppColors.background,
    ),
  ]) {
    testWidgets('${type.name}: αλλάζει χρώμα όσο είναι πατημένο',
        (tester) async {
      await pumpButton(tester, type: type);
      expect(background(tester), normal);

      final gesture =
          await tester.startGesture(tester.getCenter(find.byType(TextActionButton)));
      await tester.pumpAndSettle();
      expect(background(tester), pressed);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(background(tester), normal);
    });
  }
}
