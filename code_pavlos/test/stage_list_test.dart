import 'package:code_pavlos/models/stage.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/avatar.dart';
import 'package:code_pavlos/widgets/lock_icon.dart';
import 'package:code_pavlos/widgets/stage_list.dart';
import 'package:code_pavlos/widgets/stage_row.dart';
import 'package:code_pavlos/widgets/status_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  Future<Offset> pumpList(WidgetTester tester, Stage current) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 380, child: StageList(current: current)),
          ),
        ),
      ),
    );
    return tester.getTopLeft(find.byType(StageList));
  }

  List<StageRowState> states(WidgetTester tester) => [
        for (final row in tester.widgetList<StageRow>(find.byType(StageRow)))
          row.state,
      ];

  // Θέσεις και κείμενα από την οθόνη 08 του Figma, σε πλάτος 380.
  testWidgets('διαστάσεις και κείμενα όπως στην οθόνη 08', (tester) async {
    final origin = await pumpList(tester, Stage.active);
    expect(tester.getSize(find.byType(StageList)), const Size(380, 312));

    for (final (i, title, points, width) in [
      (0, 'Αρχάριος', '0 πόντοι', 59.0),
      (1, 'Ενεργός', '100 πόντοι', 74.0),
      (2, 'Αθλητικός', '200 πόντοι', 76.0),
      (3, 'Πρωταθλητής', '400 πόντοι', 77.0),
    ]) {
      final top = i * 80.0;
      final row = tester.getRect(find.byType(StageRow).at(i)).shift(-origin);
      expect(row, Rect.fromLTWH(0, top, 380, 72));
      expect(
        tester.getRect(find.byType(Avatar).at(i)).shift(-origin),
        Rect.fromLTWH(12, top + 12, 48, 48),
      );
      expect(find.text('ΣΤΑΔΙΟ ${i + 1}'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(title)) - origin,
        within(distance: 1, from: Offset(72, top + 39)),
      );
      final pointsRect = tester.getRect(find.text(points)).shift(-origin);
      expect(pointsRect.right, closeTo(332, 0.1));
      expect(pointsRect.width, closeTo(width, 1.1));
    }
  });

  testWidgets('οι καταστάσεις ακολουθούν το στάδιο του χρήστη',
      (tester) async {
    const unlocked = StageRowState.unlocked;
    const current = StageRowState.current;
    const locked = StageRowState.locked;
    for (final (stage, expected) in [
      (Stage.beginner, [current, locked, locked, locked]),
      (Stage.active, [unlocked, current, locked, locked]),
      (Stage.athletic, [unlocked, unlocked, current, locked]),
      (Stage.champion, [unlocked, unlocked, unlocked, current]),
    ]) {
      await pumpList(tester, stage);
      expect(states(tester), expected, reason: stage.title);
      expect(
        find.byType(LockIcon),
        findsNWidgets(expected.where((s) => s == locked).length),
      );
    }
  });

  testWidgets('ο αναγνώστης οθόνης διαβάζει κάθε γραμμή μαζί', (tester) async {
    await pumpList(tester, Stage.active);
    String label(int i) => tester
        .getSemantics(find.byType(StageRow).at(i))
        .label
        .replaceAll('\n', ', ');
    expect(label(0), 'ΣΤΑΔΙΟ 1, Αρχάριος, 0 πόντοι, Ολοκληρωμένο');
    expect(label(1), 'ΣΤΑΔΙΟ 2, Ενεργός, 100 πόντοι, Τρέχον στάδιο');
    expect(label(2), 'ΣΤΑΔΙΟ 3, Αθλητικός, 200 πόντοι, Κλειδωμένο');
  });

  testWidgets('το αστέρι είναι 24×24', (tester) async {
    await pumpList(tester, Stage.active);
    final star = find.byWidgetPredicate(
      (w) => w is StatusIcon && w.shape == StatusIconShape.star,
    );
    expect(tester.getSize(star), const Size(24, 24));
  });
}
