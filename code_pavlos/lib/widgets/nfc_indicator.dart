import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'status_icon.dart';
import 'status_indicator.dart';

/// Οι καταστάσεις του check-in (οθόνες 05, 06 και 07).
enum NfcState { waiting, error, success }

/// Το component NFC Indicator: δείχνει σε ποιο σημείο είναι το check-in.
class NfcIndicator extends StatelessWidget {
  const NfcIndicator({super.key, required this.state, this.message});

  final NfcState state;

  /// Αντικαθιστά το μήνυμα της κατάστασης.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      NfcState.waiting => StatusIndicator(
          ringColor: AppColors.background,
          ringBorderColor: AppColors.primary,
          coreColor: AppColors.background,
          coreBorderColor: AppColors.primary,
          icon: const StatusIcon(
            StatusIconShape.waves,
            color: AppColors.primaryDark,
          ),
          message: message ?? 'Πλησιάστε την κάρτα γυμναστηρίου',
        ),
      NfcState.error => StatusIndicator(
          ringColor: AppColors.border,
          ringBorderColor: AppColors.unhealthyContainer,
          coreColor: AppColors.unhealthyContainer,
          icon: const StatusIcon(StatusIconShape.close, color: AppColors.text),
          message: message ?? 'Δε διαβάστηκε. Δοκιμάστε ξανά.',
        ),
      NfcState.success => StatusIndicator(
          ringColor: AppColors.background,
          ringBorderColor: AppColors.primary,
          coreColor: AppColors.healthyContainer,
          coreBorderColor: AppColors.primary,
          icon: const StatusIcon(
            StatusIconShape.check,
            color: AppColors.primaryDark,
          ),
          message: message ?? 'Η επίσκεψη καταγράφηκε!',
        ),
    };
  }
}
