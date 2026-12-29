import 'package:flutter/material.dart';

enum TextActionButtonType { primary, secondary }

/// Το component Button/Text: κουμπί με κείμενο, σε όλο το διαθέσιμο πλάτος.
/// Τα χρώματα κάθε κατάστασης ορίζονται στο `AppTheme`.
class TextActionButton extends StatelessWidget {
  const TextActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = TextActionButtonType.primary,
  });

  final String label;
  final VoidCallback onPressed;
  final TextActionButtonType type;

  @override
  Widget build(BuildContext context) {
    final child = Text(label, textAlign: TextAlign.center);
    return switch (type) {
      TextActionButtonType.primary =>
        FilledButton(onPressed: onPressed, child: child),
      TextActionButtonType.secondary =>
        OutlinedButton(onPressed: onPressed, child: child),
    };
  }
}
