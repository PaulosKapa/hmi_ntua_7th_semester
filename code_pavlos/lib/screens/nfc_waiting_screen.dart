import 'package:flutter/material.dart';

import '../services/gym_check_in.dart';
import '../widgets/cancel_button.dart';
import '../widgets/celery_app_bar.dart';
import '../widgets/nfc_indicator.dart';
import '../widgets/screen_layout.dart';

/// Οθόνη 05: περιμένει την κάρτα του γυμναστηρίου.
class NfcWaitingScreen extends StatefulWidget {
  const NfcWaitingScreen({super.key, required this.onResult, this.checkIn});

  /// Καλείται μία φορά με το αποτέλεσμα, εκτός αν ο χρήστης φύγει πρώτα.
  final ValueChanged<CheckInResult> onResult;

  final GymCheckIn? checkIn;

  @override
  State<NfcWaitingScreen> createState() => _NfcWaitingScreenState();
}

class _NfcWaitingScreenState extends State<NfcWaitingScreen> {
  late final GymCheckIn _checkIn = widget.checkIn ?? GymCheckIn();

  @override
  void initState() {
    super.initState();
    _scan();
  }

  @override
  void dispose() {
    _checkIn.cancel();
    super.dispose();
  }

  Future<void> _scan() async {
    final result = await _checkIn.scan();
    if (mounted && result != CheckInResult.cancelled) widget.onResult(result);
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Το NFC κλείνει αμέσως, πριν τελειώσει η μετάβαση.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _checkIn.cancel();
      },
      child: ScreenLayout(
        appBar: CeleryAppBar.back(title: 'Check-in', onBack: _close),
        children: [
          const Spacer(flex: 164),
          GestureDetector(
            // Μόνο για την επίδειξη σε κινητό χωρίς NFC.
            onTap: _checkIn.failDemo,
            excludeFromSemantics: true,
            child: const NfcIndicator(state: NfcState.waiting),
          ),
          const Spacer(flex: 285),
          CancelButton(onPressed: _close),
          const Spacer(flex: 117),
        ],
      ),
    );
  }
}
