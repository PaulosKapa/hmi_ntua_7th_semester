import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Δύο ομόκεντροι κύκλοι με εικονίδιο 48×48 και μήνυμα από κάτω.
/// Κοινή μορφή για τα components που δείχνουν ένα αποτέλεσμα.
class StatusIndicator extends StatelessWidget {
  const StatusIndicator({
    super.key,
    required this.ringColor,
    required this.ringBorderColor,
    required this.coreColor,
    this.coreBorderColor,
    required this.icon,
    required this.message,
  });

  final Color ringColor;
  final Color ringBorderColor;
  final Color coreColor;

  /// Χωρίς χρώμα, ο εσωτερικός κύκλος δεν έχει περίγραμμα.
  final Color? coreBorderColor;

  final Widget icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.l,
      children: [
        _circle(
          size: 160,
          color: ringColor,
          borderColor: ringBorderColor,
          child: _circle(
            size: 112,
            color: coreColor,
            borderColor: coreBorderColor,
            child: SizedBox.square(dimension: 48, child: icon),
          ),
        ),
        // Ο αναγνώστης οθόνης διαβάζει το μήνυμα μόλις αλλάξει.
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
        ),
      ],
    );
  }

  static Widget _circle({
    required double size,
    required Color color,
    required Color? borderColor,
    required Widget child,
  }) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: borderColor == null
              ? null
              : Border.all(color: borderColor, width: 2),
        ),
        child: Center(child: child),
      ),
    );
  }
}
