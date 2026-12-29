import 'package:code_pavlos/models/stage.dart';
import 'package:code_pavlos/models/user_progress.dart';
import 'package:code_pavlos/screens/progress_screen.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/app_bar_back_button.dart';
import 'package:code_pavlos/widgets/avatar.dart';
import 'package:code_pavlos/widgets/celery_navigation_bar.dart';
import 'package:code_pavlos/widgets/info_label.dart';
import 'package:code_pavlos/widgets/level_progress.dart';
import 'package:code_pavlos/widgets/stage_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late UserProgress user;

  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  Future<void> openScreen(
    WidgetTester tester, {
    int points = 140,
    Size size = const Size(412, 917),
  }) async {
    SharedPreferences.setMockInitialValues({'user_points': points});
    user = UserProgress();
    await user.load();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(context, ProgressScreen.route(user)),
            child: const Text('αρχική οθόνη'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('αρχική οθόνη'));
    await tester.pumpAndSettle();
  }

  testWidgets('θέσεις όπως στο Figma', (tester) async {
    await openScreen(tester);
    for (final (type, top, height) in [
      (LevelProgress, 150.0, 200.0),
      (InfoLabel, 362.0, 17.0),
      (StageList, 408.0, 312.0),
      (CeleryNavigationBar, 805.0, 69.0),
    ]) {
      final rect = tester.getRect(find.byType(type));
      expect(rect.top, closeTo(top, 1), reason: '$type');
      expect(rect.height, closeTo(height, 1), reason: '$type');
      expect(rect.center.dx, closeTo(206, 0.5), reason: '$type');
    }
    final avatar = tester.getRect(find.byType(Avatar).first);
    expect(avatar.size, const Size(140, 140));
    expect(avatar.top, closeTo(180, 1));
  });

  testWidgets('0 πόντοι: στάδιο 1 και άδειο δαχτυλίδι', (tester) async {
    await openScreen(tester, points: 0);
    expect(find.text('ΣΤΑΔΙΟ 1 - 0/100 ΠΟΝΤΟΙ'), findsOneWidget);
    expect(
      tester.widget<LevelProgress>(find.byType(LevelProgress)).progress,
      0,
    );
    expect(
      tester.widget<StageList>(find.byType(StageList)).current,
      Stage.beginner,
    );
  });

  testWidgets('ανανεώνεται όταν αλλάξουν οι πόντοι', (tester) async {
    await openScreen(tester, points: 190);
    await user.recordCheckIn();
    await tester.pump();
    expect(find.text('ΣΤΑΔΙΟ 3 - 210/400 ΠΟΝΤΟΙ'), findsOneWidget);
    expect(
      tester.widget<Avatar>(find.byType(Avatar).first).stage,
      Stage.athletic,
    );
  });

  for (final (name, action) in <(String, Future<void> Function(WidgetTester))>[
    ('βελάκι', (t) => t.tap(find.byType(AppBarBackButton))),
    ('καρτέλα Αρχική', (t) => t.tap(find.text('Αρχική'))),
    (
      'σύρσιμο του avatar',
      (t) => t.drag(find.byType(Avatar).first, const Offset(80, 0)),
    ),
  ]) {
    testWidgets('$name: γυρνά στην αρχική', (tester) async {
      await openScreen(tester);
      await action(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ProgressScreen), findsNothing);
      expect(find.text('αρχική οθόνη'), findsOneWidget);
    });
  }

  testWidgets('σε μικρό κινητό κάνει κύλιση και η μπάρα μένει στη θέση της',
      (tester) async {
    await openScreen(tester, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(CeleryNavigationBar));
    expect(bar.bottom, lessThan(568));

    // Από σημείο της λίστας που φαίνεται, πάνω από τη μπάρα.
    await tester.dragFrom(Offset(160, bar.top - 20), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Πρωταθλητής')).bottom,
      lessThanOrEqualTo(bar.top),
    );
    expect(tester.getRect(find.byType(CeleryNavigationBar)), bar);
  });
}
