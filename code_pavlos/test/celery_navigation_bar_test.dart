import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/celery_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
  });

  Future<Offset> pumpBar(
    WidgetTester tester,
    NavTab active, [
    ValueChanged<NavTab>? onSelected,
  ]) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 380,
              child: CeleryNavigationBar(
                active: active,
                onSelected: onSelected ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    return tester.getTopLeft(find.byType(CeleryNavigationBar));
  }

  Finder item(NavTab tab) => find.ancestor(
        of: find.text(tab.label),
        matching: find.byType(Container),
      );

  Color? color(WidgetTester tester, NavTab tab) =>
      (tester.widget<Container>(item(tab).first).decoration! as BoxDecoration)
          .color;

  // Θέσεις από τις οθόνες 01 και 08 του Figma, σε μπάρα 380×69.
  testWidgets('διαστάσεις και θέσεις όπως στο Figma', (tester) async {
    final origin = await pumpBar(tester, NavTab.home);
    expect(
      tester.getSize(find.byType(CeleryNavigationBar)),
      const Size(380, 69),
    );
    expect(
      tester.getRect(item(NavTab.home).first).shift(-origin),
      const Rect.fromLTWH(8, 8, 178, 53),
    );
    expect(
      tester.getRect(item(NavTab.progress).first).shift(-origin),
      const Rect.fromLTWH(194, 8, 178, 53),
    );
    expect(tester.getSize(find.text('Αρχική')).width, closeTo(68, 1));
    expect(tester.getSize(find.text('Εξέλιξη')).width, closeTo(75, 1));
  });

  for (final (active, other) in [
    (NavTab.home, NavTab.progress),
    (NavTab.progress, NavTab.home),
  ]) {
    testWidgets('ενεργή "${active.label}": χρώματα και πάτημα',
        (tester) async {
      final selected = <NavTab>[];
      await pumpBar(tester, active, selected.add);
      expect(color(tester, active), AppColors.primary);
      expect(color(tester, other), AppColors.surface);

      await tester.tap(find.text(active.label));
      expect(selected, isEmpty, reason: 'η ανοιχτή καρτέλα δεν κάνει τίποτα');

      final box = tester.getRect(item(other).first);
      await tester.tapAt(box.topLeft + const Offset(12, 12));
      expect(selected, [other]);
    });
  }

  testWidgets('ο αναγνώστης οθόνης ξέρει ποια καρτέλα είναι ανοιχτή',
      (tester) async {
    await pumpBar(tester, NavTab.progress);
    expect(
      tester.getSemantics(find.text('Εξέλιξη')),
      isSemantics(label: 'Εξέλιξη', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Αρχική')),
      isSemantics(
        label: 'Αρχική',
        isButton: true,
        isSelected: false,
        hasTapAction: true,
      ),
    );
  });
}
