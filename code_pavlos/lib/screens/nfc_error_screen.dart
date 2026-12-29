import 'package:flutter/material.dart';

import '../services/gym_check_in.dart';
import '../services/haptics.dart';
import '../widgets/cancel_button.dart';
import '../widgets/celery_app_bar.dart';
import '../widgets/nfc_indicator.dart';
import '../widgets/screen_layout.dart';
import '../widgets/text_action_button.dart';

/// Οθόνη 06: το check-in απέτυχε. Ανοίγει με 3 σύντομους παλμούς.
class NfcErrorScreen extends StatefulWidget {
  const NfcErrorScreen({
    super.key,
    required this.result,
    required this.onRetry,
  });

  /// Γιατί απέτυχε. Αλλάζει το μήνυμα όταν το NFC είναι κλειστό.
  final CheckInResult result;

  final VoidCallback onRetry;

  @override
  State<NfcErrorScreen> createState() => _NfcErrorScreenState();
}

class _NfcErrorScreenState extends State<NfcErrorScreen> {
  @override
  void initState() {
    super.initState();
    Haptics.error.play();
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final nfcDisabled = widget.result == CheckInResult.nfcDisabled;
    return ScreenLayout(
      appBar: CeleryAppBar.back(title: 'Check-in', onBack: _close),
      children: [
        const Spacer(flex: 164),
        NfcIndicator(
          state: NfcState.error,
          message: nfcDisabled
              ? 'Το NFC είναι κλειστό. Ανοίξτε το από τις ρυθμίσεις.'
              : null,
        ),
        const Spacer(flex: 198),
        TextActionButton(label: 'Δοκιμάστε ξανά', onPressed: widget.onRetry),
        const Spacer(flex: 31),
        CancelButton(onPressed: _close),
        const Spacer(flex: 117),
      ],
    );
  }
}
