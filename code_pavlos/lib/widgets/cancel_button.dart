import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Το component Cancel/Button: στρογγυλό κουμπί ακύρωσης 56×56.
/// Με `onPressed: null` εμφανίζεται ανενεργό.
class CancelButton extends StatelessWidget {
  const CancelButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      iconSize: 24,
      // Όχι tooltip: στο παρατεταμένο πάτημα θα ακύρωνε το tap.
      icon: const Icon(Icons.cancel_outlined, semanticLabel: 'Ακύρωση'),
      style: ButtonStyle(
        fixedSize: const WidgetStatePropertyAll(Size.square(_size)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.disabled
              : AppColors.cancel,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.cancelText.withValues(alpha: 0.38)
              : AppColors.cancelText,
        ),
        overlayColor: WidgetStatePropertyAll(
          AppColors.cancelText.withValues(alpha: 0.08),
        ),
        splashFactory: const _CancelRippleFactory(),
        // Όσο πατιέται, ο κύκλος γίνεται τετράγωνο με στρογγυλές γωνίες.
        shape: WidgetStateProperty.resolveWith(
          (states) => RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              states.contains(WidgetState.pressed) ? 12 : _size / 2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Κυματισμός με 10% λευκό, πάνω από το στρώμα 8% της πατημένης κατάστασης.
/// Το `ButtonStyle` δέχεται ένα κοινό χρώμα και για τα δύο, γι' αυτό το χρώμα
/// του κυματισμού ορίζεται εδώ.
class _CancelRippleFactory extends InteractiveInkFeatureFactory {
  const _CancelRippleFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    return InkRipple.splashFactory.create(
      controller: controller,
      referenceBox: referenceBox,
      position: position,
      color: AppColors.cancelText.withValues(alpha: 0.1),
      textDirection: textDirection,
      containedInkWell: containedInkWell,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      customBorder: customBorder,
      radius: radius,
      onRemoved: onRemoved,
    );
  }
}
