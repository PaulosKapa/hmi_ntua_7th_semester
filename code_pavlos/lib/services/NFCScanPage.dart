import 'dart:async';
import 'package:nfc_manager/nfc_manager.dart';

class Nfcscanpage {
  Future<bool> startNFC() async {
    String nfcData = "";
    final isAvailable = await NfcManager.instance.checkAvailability();
    
    if (isAvailable == NfcAvailability.enabled) {
      final completer = Completer<bool>(); // 1. Δημιουργούμε αναμονή

      await NfcManager.instance.startSession(
        pollingOptions: {NfcPollingOption.iso14443},
        onDiscovered: (NfcTag tag) async {
          nfcData = tag.data.toString();
          await NfcManager.instance.stopSession(); // Κλείνει το διάβασμα
          
          if (nfcData == "Gym") {
            completer.complete(true); // 2. Επιστρέφει true όταν διαβαστεί
          } else {
            completer.complete(false);
          }
        },
      );

      return completer.future; // 3. Περιμένει εδώ μέχρι να χτυπήσει η κάρτα
    } else {
      return false;
    }
  }
}
