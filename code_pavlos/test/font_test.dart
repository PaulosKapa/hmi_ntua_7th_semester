import 'package:code_pavlos/theme/app_text_styles.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('η Inter φορτώνει και τα βάρη της ξεχωρίζουν', (tester) async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter.ttf')))
        .load();
    double width(FontWeight w) {
      final painter = TextPainter(
        text: TextSpan(
          text: 'Δοκιμάστε ξανά',
          style: AppTextStyles.title.copyWith(fontWeight: w),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return painter.width;
    }

    expect(width(FontWeight.w500), greaterThan(width(FontWeight.w400)));
    expect(width(FontWeight.w700), greaterThan(width(FontWeight.w500)));
  });
}
