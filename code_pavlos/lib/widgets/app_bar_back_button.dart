import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Το στοιχείο Back του App Bar: βελάκι 32×32 αριστερά, σε περιοχή αφής 88×56.
/// Δεν έχει εφέ στο πάτημα, όπως στις οθόνες του Figma.
class AppBarBackButton extends StatelessWidget {
  const AppBarBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Πίσω',
      child: GestureDetector(
        // Όλη η περιοχή δέχεται αφή, όχι μόνο το βελάκι.
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: const SizedBox(
          width: 88,
          height: 56,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.chevron_left,
              size: 32,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ),
    );
  }
}
