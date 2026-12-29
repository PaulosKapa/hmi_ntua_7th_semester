import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

enum NavTab {
  home('Αρχική'),
  progress('Εξέλιξη');

  const NavTab(this.label);

  final String label;
}

/// Το component Navigation Bar: οι δύο καρτέλες των οθονών 01 και 08.
class CeleryNavigationBar extends StatelessWidget {
  const CeleryNavigationBar({
    super.key,
    required this.active,
    required this.onSelected,
  });

  final NavTab active;

  /// Καλείται μόνο για την καρτέλα που δεν είναι ήδη ανοιχτή.
  final ValueChanged<NavTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          for (final tab in NavTab.values)
            Expanded(
              child: _NavItem(
                label: tab.label,
                active: tab == active,
                onTap: tab == active ? null : () => onSelected(tab),
              ),
            ),
        ],
      ),
    );
  }
}

/// Το component Nav Item. Δεν έχει εφέ στο πάτημα, όπως στο Figma.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: active,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 53,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style:
                  AppTextStyles.heading.copyWith(color: AppColors.primaryDark),
            ),
          ),
        ),
      ),
    );
  }
}
