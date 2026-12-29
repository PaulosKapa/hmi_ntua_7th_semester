import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/app_bar_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, VoidCallback onPressed) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(child: AppBarBackButton(onPressed: onPressed)),
        ),
      ),
    );
  }

  testWidgets('περιοχή 88×56 με το βελάκι 32×32 αριστερά', (tester) async {
    await pumpButton(tester, () {});
    final area = tester.getRect(find.byType(AppBarBackButton));
    final icon = tester.getRect(find.byType(Icon));
    expect(area.size, const Size(88, 56));
    expect(icon.size, const Size(32, 32));
    expect(icon.topLeft - area.topLeft, const Offset(0, 12));
    expect(tester.widget<Icon>(find.byType(Icon)).color, AppColors.primaryDark);
  });

  testWidgets('δέχεται αφή και έξω από το βελάκι', (tester) async {
    var taps = 0;
    await pumpButton(tester, () => taps++);
    final area = tester.getRect(find.byType(AppBarBackButton));
    await tester.tapAt(area.centerRight - const Offset(4, 0));
    await tester.tapAt(area.topLeft + const Offset(4, 4));
    expect(taps, 2);
  });

  testWidgets('έχει όνομα για τον αναγνώστη οθόνης', (tester) async {
    await pumpButton(tester, () {});
    expect(
      tester.getSemantics(find.byType(AppBarBackButton)),
      isSemantics(label: 'Πίσω', isButton: true, hasTapAction: true),
    );
  });
}
