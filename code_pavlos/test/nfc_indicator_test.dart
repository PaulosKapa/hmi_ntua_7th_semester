import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/nfc_indicator.dart';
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

  for (final (state, message, shape, core) in [
    (
      NfcState.waiting,
      'Πλησιάστε την κάρτα γυμναστηρίου',
      StatusIconShape.waves,
      AppColors.background,
    ),
    (
      NfcState.error,
      'Δε διαβάστηκε. Δοκιμάστε ξανά.',
      StatusIconShape.close,
      AppColors.unhealthyContainer,
    ),
    (
      NfcState.success,
      'Η επίσκεψη καταγράφηκε!',
      StatusIconShape.check,
      AppColors.healthyContainer,
    ),
  ]) {
    testWidgets('${state.name}: μήνυμα, εικονίδιο, χρώμα και διαστάσεις',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: Center(child: NfcIndicator(state: state))),
        ),
      );

      expect(find.text(message), findsOneWidget);
      expect(
        tester.widget<StatusIcon>(find.byType(StatusIcon)).shape,
        shape,
      );

      final circles = find.descendant(
        of: find.byType(NfcIndicator),
        matching: find.byType(DecoratedBox),
      );
      expect(tester.getSize(circles.first), const Size(160, 160));
      expect(tester.getSize(circles.last), const Size(112, 112));
      final decoration =
          tester.widget<DecoratedBox>(circles.last).decoration as BoxDecoration;
      expect(decoration.color, core);

      // Μία γραμμή κειμένου, 16 px κάτω από τον κύκλο: σύνολο 191 στο Figma.
      expect(
        tester.getSize(find.byType(NfcIndicator)).height,
        closeTo(191, 1),
      );
    });
  }
}
