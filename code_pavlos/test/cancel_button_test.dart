import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/cancel_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, VoidCallback? onPressed) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: const ValueKey('capture'),
              child: CancelButton(onPressed: onPressed),
            ),
          ),
        ),
      ),
    );
  }

  Material material(WidgetTester tester) => tester.widget<Material>(
        find.descendant(
          of: find.byType(CancelButton),
          matching: find.byType(Material),
        ),
      );

  BorderRadiusGeometry radius(WidgetTester tester) =>
      (material(tester).shape! as RoundedRectangleBorder).borderRadius;

  testWidgets('είναι κόκκινο, 56×56, και καλεί το onPressed', (tester) async {
    var taps = 0;
    await pumpButton(tester, () => taps++);
    expect(tester.getSize(find.byType(CancelButton)), const Size(56, 56));
    expect(material(tester).color, AppColors.cancel);

    await tester.tap(find.byType(CancelButton));
    expect(taps, 1);
  });

  testWidgets('οι γωνίες αλλάζουν όσο είναι πατημένο', (tester) async {
    await pumpButton(tester, () {});
    expect(radius(tester), BorderRadius.circular(28));

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(CancelButton)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(radius(tester), BorderRadius.circular(12));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(radius(tester), BorderRadius.circular(28));
  });

  testWidgets('πατημένο: λευκό στρώμα 8% και κυματισμός 10%', (tester) async {
    // Το χρώμα που ζωγραφίζεται στο αριστερό μέρος του κουμπιού.
    Future<Color> paintedColor() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('capture')),
      );
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = (await image.toByteData())!;
        final i = (28 * image.width + 6) * 4;
        image.dispose();
        return Color.fromARGB(
          data.getUint8(i + 3),
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      }))!;
    }

    void expectColor(Color actual, Color expected) {
      expect(actual.r, closeTo(expected.r, 1.5 / 255));
      expect(actual.g, closeTo(expected.g, 1.5 / 255));
      expect(actual.b, closeTo(expected.b, 1.5 / 255));
    }

    await pumpButton(tester, () {});
    expectColor(await paintedColor(), AppColors.cancel);

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(CancelButton)));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final layer = Color.alphaBlend(
      AppColors.cancelText.withValues(alpha: 0.08),
      AppColors.cancel,
    );
    expectColor(
      await paintedColor(),
      Color.alphaBlend(AppColors.cancelText.withValues(alpha: 0.1), layer),
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expectColor(await paintedColor(), AppColors.cancel);
  });

  testWidgets('λειτουργεί και με παρατεταμένο πάτημα', (tester) async {
    var taps = 0;
    await pumpButton(tester, () => taps++);
    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(CancelButton)));
    await tester.pump(const Duration(seconds: 2));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('χωρίς onPressed είναι ανενεργό', (tester) async {
    await pumpButton(tester, null);
    expect(material(tester).color, AppColors.disabled);
  });

  testWidgets('έχει όνομα για τον αναγνώστη οθόνης', (tester) async {
    await pumpButton(tester, () {});
    expect(find.bySemanticsLabel('Ακύρωση'), findsOneWidget);
  });
}
