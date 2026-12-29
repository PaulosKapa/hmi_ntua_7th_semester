import 'package:code_pavlos/screens/nfc_waiting_screen.dart';
import 'package:code_pavlos/services/gym_check_in.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/app_bar_back_button.dart';
import 'package:code_pavlos/widgets/cancel_button.dart';
import 'package:code_pavlos/widgets/celery_app_bar.dart';
import 'package:code_pavlos/widgets/nfc_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/nfc_manager.dart';

import 'fake_nfc.dart';

void main() {
  late List<CheckInResult> results;

  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  /// Ανοίγει την 05 πάνω από μια αρχική οθόνη, όπως στην εφαρμογή.
  Future<void> openScreen(
    WidgetTester tester,
    FakeNfc nfc, {
    Size size = const Size(412, 917),
  }) async {
    results = [];
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => NfcWaitingScreen(
                  onResult: results.add,
                  checkIn: GymCheckIn(nfc: nfc, readText: fakeTagText),
                ),
              ),
            ),
            child: const Text('αρχική'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('αρχική'));
    await tester.pumpAndSettle();
  }

  testWidgets('θέσεις όπως στο Figma', (tester) async {
    await openScreen(tester, FakeNfc());
    expect(
      tester.getRect(find.byType(CeleryAppBar)),
      const Rect.fromLTWH(16, 40, 380, 64),
    );
    final indicator = tester.getRect(find.byType(NfcIndicator));
    expect(indicator.top, closeTo(268, 1));
    expect(indicator.center.dx, closeTo(206, 0.5));
    final cancel = tester.getRect(find.byType(CancelButton));
    expect(cancel.top, closeTo(744, 1));
    expect(cancel.left, 178);
    await tester.tap(find.byType(CancelButton));
    await tester.pumpAndSettle();
  });

  testWidgets('χωρά και σε μικρό κινητό', (tester) async {
    await openScreen(tester, FakeNfc(), size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(CancelButton)).bottom,
      lessThan(568),
    );
    await tester.tap(find.byType(CancelButton));
    await tester.pumpAndSettle();
  });

  testWidgets('κάρτα γυμναστηρίου: επιτυχία, μία φορά', (tester) async {
    final nfc = FakeNfc();
    await openScreen(tester, nfc);
    nfc.tap('Gym');
    await tester.pumpAndSettle();
    expect(results, [CheckInResult.success]);
  });

  testWidgets('άλλη κάρτα: σφάλμα', (tester) async {
    final nfc = FakeNfc();
    await openScreen(tester, nfc);
    nfc.tap('Εισιτήριο');
    await tester.pumpAndSettle();
    expect(results, [CheckInResult.unreadable]);
  });

  for (final (name, button) in [
    ('Χ', CancelButton),
    ('βελάκι', AppBarBackButton),
  ]) {
    testWidgets('$name: κλείνει την οθόνη και το NFC, χωρίς αποτέλεσμα',
        (tester) async {
      final nfc = FakeNfc();
      await openScreen(tester, nfc);
      expect(nfc.listening, isTrue);
      await tester.tap(find.byType(button));
      await tester.pumpAndSettle();
      expect(find.byType(NfcWaitingScreen), findsNothing);
      expect(find.text('αρχική'), findsOneWidget);
      expect(nfc.listening, isFalse);
      expect(results, isEmpty);
    });
  }

  testWidgets('χωρίς NFC: πάτημα στον κύκλο δείχνει το σφάλμα',
      (tester) async {
    await openScreen(
      tester,
      FakeNfc(availability: NfcAvailability.unsupported),
    );
    await tester.tap(find.byType(NfcIndicator));
    await tester.pumpAndSettle();
    expect(results, [CheckInResult.unreadable]);
  });
}
