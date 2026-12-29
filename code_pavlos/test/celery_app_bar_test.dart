import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/app_bar_back_button.dart';
import 'package:code_pavlos/widgets/celery_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  Future<Rect> pumpBar(WidgetTester tester, CeleryAppBar bar) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: SizedBox(width: 380, child: bar))),
      ),
    );
    return tester.getRect(find.byType(CeleryAppBar));
  }

  // Οι θέσεις είναι από τις οθόνες του Figma, σε μπάρα 380×64.
  testWidgets('Home: τίτλος και πόντοι, χωρίς βελάκι', (tester) async {
    final bar = await pumpBar(tester, const CeleryAppBar.home(points: 120));
    expect(bar.size, const Size(380, 64));
    expect(find.byType(AppBarBackButton), findsNothing);

    final title = tester.getRect(find.text('CELERY')).shift(-bar.topLeft);
    expect(title.left, 112);
    expect(title.width, 156);

    final points = tester.getRect(find.text('120 ΠΟΝΤΟΙ')).shift(-bar.topLeft);
    expect(points.right, closeTo(368, 0.1));
    expect(points.width, closeTo(83, 1));
    expect(points.center.dy, closeTo(32, 0.6));
  });

  testWidgets('Home: χωρούν και τετραψήφιοι πόντοι', (tester) async {
    final bar = await pumpBar(tester, const CeleryAppBar.home(points: 9999));
    final points =
        tester.getRect(find.text('9999 ΠΟΝΤΟΙ')).shift(-bar.topLeft);
    expect(points.left, greaterThanOrEqualTo(280));
    expect(points.right, closeTo(368, 0.1));
    expect(tester.takeException(), isNull);
  });

  for (final title in ['Σάρωση', 'Αποτέλεσμα', 'Check-in', 'Εξέλιξη']) {
    testWidgets('Back: "$title" σε μία γραμμή, στο κέντρο', (tester) async {
      final bar =
          await pumpBar(tester, CeleryAppBar.back(title: title, onBack: () {}));
      expect(bar.size, const Size(380, 64));

      final back =
          tester.getRect(find.byType(AppBarBackButton)).shift(-bar.topLeft);
      expect(back, const Rect.fromLTWH(12, 4, 88, 56));

      final text = tester.getRect(find.text(title)).shift(-bar.topLeft);
      expect(text.center.dx, 190);
      expect(text.height, closeTo(29, 1));
    });
  }

  testWidgets('Back: το βελάκι καλεί το onBack', (tester) async {
    var taps = 0;
    await pumpBar(
      tester,
      CeleryAppBar.back(title: 'Εξέλιξη', onBack: () => taps++),
    );
    await tester.tap(find.byType(AppBarBackButton));
    expect(taps, 1);
  });
}
