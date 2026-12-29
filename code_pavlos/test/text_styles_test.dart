import 'package:code_pavlos/theme/app_text_styles.dart';
import 'package:code_pavlos/theme/app_theme.dart';
import 'package:code_pavlos/widgets/text_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Τα text styles του Figma έχουν διάκενο γραμμάτων 0 και αυτόματο ύψος
/// γραμμής. Το Material δεν πρέπει να προσθέτει δικές του τιμές.
void main() {
  const styles = {
    'title': AppTextStyles.title,
    'heading': AppTextStyles.heading,
    'label': AppTextStyles.label,
    'body': AppTextStyles.body,
    'caption': AppTextStyles.caption,
  };

  testWidgets('τα κείμενα κρατούν τις τιμές του Figma', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              for (final e in styles.entries) Text(e.key, style: e.value),
              const Text('default'),
              TextActionButton(label: 'button', onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    for (final text in [...styles.keys, 'default', 'button']) {
      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style.letterSpacing ?? 0, 0, reason: '$text: letterSpacing');
      expect(
        style.height ?? kTextHeightNone,
        kTextHeightNone,
        reason: '$text: height',
      );
    }
  });
}
