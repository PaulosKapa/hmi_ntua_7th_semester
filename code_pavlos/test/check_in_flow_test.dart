import 'package:code_pavlos/models/user_progress.dart';
import 'package:code_pavlos/screens/check_in_flow.dart';
import 'package:code_pavlos/screens/check_in_success_screen.dart';
import 'package:code_pavlos/screens/nfc_error_screen.dart';
import 'package:code_pavlos/screens/nfc_waiting_screen.dart';
import 'package:code_pavlos/screens/progress_screen.dart';
import 'package:code_pavlos/services/gym_check_in.dart';
import 'package:code_pavlos/services/haptics.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/app_bar_back_button.dart';
import 'package:code_pavlos/widgets/cancel_button.dart';
import 'package:code_pavlos/widgets/info_label.dart';
import 'package:code_pavlos/widgets/nfc_indicator.dart';
import 'package:code_pavlos/widgets/point_chip.dart';
import 'package:code_pavlos/widgets/text_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_nfc.dart';

void main() {
  late List<Object?> vibrations;
  late UserProgress user;

  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  Future<void> startFlow(
    WidgetTester tester,
    FakeNfc nfc, {
    Size size = const Size(412, 917),
  }) async {
    vibrations = [];
    // Ο χρήστης του prototype, πριν από το check-in.
    SharedPreferences.setMockInitialValues({
      'user_points': 120,
      'gym_visits': 2,
    });
    user = UserProgress();
    await user.load();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('vibration'),
      (call) async {
        if (call.method == 'vibrate') {
          vibrations.add((call.arguments as Map)['pattern']);
        }
        return null;
      },
    );
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final flow = CheckInFlow(
      user: user,
      createCheckIn: () => GymCheckIn(nfc: nfc, readText: fakeTagText),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => flow.start(context),
            child: const Text('αρχική'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('αρχική'));
    await tester.pumpAndSettle();
  }

  Future<void> openError(WidgetTester tester, FakeNfc nfc, {Size? size}) async {
    await startFlow(tester, nfc, size: size ?? const Size(412, 917));
    nfc.tap('άλλη κάρτα');
    await tester.pumpAndSettle();
    expect(find.byType(NfcErrorScreen), findsOneWidget);
  }

  testWidgets('06: θέσεις όπως στο Figma', (tester) async {
    await openError(tester, FakeNfc());
    expect(
      tester.getRect(find.byType(NfcIndicator)).top,
      closeTo(268, 1),
    );
    final retry = tester.getRect(find.byType(TextActionButton));
    expect(retry.top, closeTo(657, 1));
    expect(retry.size, const Size(380, 56));
    final cancel = tester.getRect(find.byType(CancelButton));
    expect(cancel.top, closeTo(744, 1));
    expect(cancel.left, 178);
    expect(find.text('Δε διαβάστηκε. Δοκιμάστε ξανά.'), findsOneWidget);
  });

  testWidgets('06: δονείται μία φορά με 3 παλμούς', (tester) async {
    await openError(tester, FakeNfc());
    expect(vibrations, [Haptics.error.pattern]);
  });

  testWidgets('06: "Δοκιμάστε ξανά" γυρνά στην 05 και ξαναδιαβάζει',
      (tester) async {
    final nfc = FakeNfc();
    await openError(tester, nfc);
    expect(nfc.listening, isFalse);
    await tester.tap(find.text('Δοκιμάστε ξανά'));
    await tester.pumpAndSettle();
    expect(find.byType(NfcErrorScreen), findsNothing);
    expect(find.byType(NfcWaitingScreen), findsOneWidget);
    expect(nfc.listening, isTrue);

    nfc.tap('άλλη κάρτα');
    await tester.pumpAndSettle();
    expect(find.byType(NfcErrorScreen), findsOneWidget);
    expect(vibrations, hasLength(2));
  });

  for (final (name, button) in [
    ('Χ', CancelButton),
    ('βελάκι', AppBarBackButton),
  ]) {
    testWidgets('06: το $name γυρνά κατευθείαν στην αρχική', (tester) async {
      await openError(tester, FakeNfc());
      await tester.tap(find.byType(button));
      await tester.pumpAndSettle();
      expect(find.text('αρχική'), findsOneWidget);
      expect(find.byType(NfcWaitingScreen), findsNothing);
      expect(find.byType(NfcErrorScreen), findsNothing);
    });
  }

  testWidgets('06: άλλο μήνυμα όταν το NFC είναι κλειστό', (tester) async {
    await startFlow(tester, FakeNfc(availability: NfcAvailability.disabled));
    expect(
      find.text('Το NFC είναι κλειστό. Ανοίξτε το από τις ρυθμίσεις.'),
      findsOneWidget,
    );
    expect(find.text('Δε διαβάστηκε. Δοκιμάστε ξανά.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('06: χωρά και σε μικρό κινητό', (tester) async {
    await openError(tester, FakeNfc(), size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(CancelButton)).bottom, lessThan(568));
  });

  Future<void> openSuccess(
    WidgetTester tester,
    FakeNfc nfc, {
    Size size = const Size(412, 917),
  }) async {
    await startFlow(tester, nfc, size: size);
    nfc.tap('Gym');
    await tester.pumpAndSettle();
    expect(find.byType(CheckInSuccessScreen), findsOneWidget);
  }

  testWidgets('07: θέσεις και κείμενα όπως στο Figma', (tester) async {
    await openSuccess(tester, FakeNfc());
    double top(Type type) => tester.getRect(find.byType(type)).top;
    expect(top(NfcIndicator), closeTo(268, 1));
    expect(top(PointChip), closeTo(522, 1));
    expect(top(InfoLabel), closeTo(555, 1));
    expect(top(TextActionButton), closeTo(744, 1));
    expect(find.text('+20 πόντοι'), findsOneWidget);
    expect(find.text('Σύνολο: 140 πόντοι'), findsOneWidget);
    expect(find.text('Δες την εξέλιξη'), findsOneWidget);
  });

  testWidgets('07: +20 πόντοι και μία επίσκεψη, που αποθηκεύονται',
      (tester) async {
    await openSuccess(tester, FakeNfc());
    expect(user.points, 140);
    expect(user.gymVisits, 3);

    // Σαν να έκλεισε και άνοιξε ξανά η εφαρμογή.
    final reopened = UserProgress();
    await reopened.load();
    expect(reopened.points, 140);
    expect(reopened.gymVisits, 3);
  });

  testWidgets('07: δονείται μία φορά με 1 παλμό', (tester) async {
    await openSuccess(tester, FakeNfc());
    expect(vibrations, [Haptics.success.pattern]);
  });

  testWidgets('07: "Δες την εξέλιξη" ανοίγει την 08 με τους νέους πόντους',
      (tester) async {
    await openSuccess(tester, FakeNfc());
    await tester.tap(find.text('Δες την εξέλιξη'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.text('ΣΤΑΔΙΟ 2 - 140/200 ΠΟΝΤΟΙ'), findsOneWidget);

    // Από την 08 το βελάκι πάει στην αρχική, όχι πίσω στην 07.
    await tester.tap(find.byType(AppBarBackButton));
    await tester.pumpAndSettle();
    expect(find.text('αρχική'), findsOneWidget);
    expect(find.byType(CheckInSuccessScreen), findsNothing);
  });

  testWidgets('07: το βελάκι γυρνά στην αρχική', (tester) async {
    await openSuccess(tester, FakeNfc());
    await tester.tap(find.byType(AppBarBackButton));
    await tester.pumpAndSettle();
    expect(find.text('αρχική'), findsOneWidget);
    expect(find.byType(CheckInSuccessScreen), findsNothing);
  });

  testWidgets('07: δεύτερο check-in προσθέτει ξανά πόντους', (tester) async {
    final nfc = FakeNfc();
    await openSuccess(tester, nfc);
    await tester.tap(find.byType(AppBarBackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('αρχική'));
    await tester.pumpAndSettle();
    nfc.tap('Gym');
    await tester.pumpAndSettle();
    expect(find.text('Σύνολο: 160 πόντοι'), findsOneWidget);
    expect(user.gymVisits, 4);
  });

  testWidgets('07: χωρά και σε μικρό κινητό', (tester) async {
    await openSuccess(tester, FakeNfc(), size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(TextActionButton)).bottom, lessThan(568));
  });

  testWidgets('σφάλμα και ακύρωση δεν δίνουν πόντους', (tester) async {
    await openError(tester, FakeNfc());
    await tester.tap(find.byType(CancelButton));
    await tester.pumpAndSettle();
    expect(user.points, 120);
    expect(user.gymVisits, 2);
  });

  testWidgets('05: το NFC κλείνει μόλις πατηθεί το Χ', (tester) async {
    final nfc = FakeNfc();
    await startFlow(tester, nfc);
    await tester.tap(find.byType(CancelButton));
    await tester.pump(const Duration(milliseconds: 50));
    expect(nfc.listening, isFalse);
    await tester.pumpAndSettle();
    expect(find.text('αρχική'), findsOneWidget);
    expect(vibrations, isEmpty);
  });
}
