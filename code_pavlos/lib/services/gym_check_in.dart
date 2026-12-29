import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:ndef_record/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';

enum CheckInResult {
  /// Διαβάστηκε κάρτα γυμναστηρίου.
  success,

  /// Διαβάστηκε άλλη κάρτα ή η ανάγνωση απέτυχε.
  unreadable,

  /// Δεν πλησίασε κάρτα μέσα στο χρονικό όριο.
  timedOut,

  /// Ο χρήστης έφυγε από την οθόνη.
  cancelled,

  /// Το NFC είναι κλειστό στις ρυθμίσεις.
  nfcDisabled,
}

/// Περιμένει την κάρτα του γυμναστηρίου: NFC tag με το κείμενο "Gym".
///
/// Σε κινητό χωρίς NFC (π.χ. emulator) κάνει επίδειξη, όπως το prototype:
/// μετά από [demoDelay] επιτυχία, ή σφάλμα αν κληθεί το [failDemo].
class GymCheckIn {
  GymCheckIn({
    NfcManager? nfc,
    String? Function(NfcTag tag) readText = readTagText,
    this.timeout = const Duration(seconds: 20),
    this.demoDelay = const Duration(seconds: 2),
  })  : _nfc = nfc,
        _readText = readText;

  static const String gymText = 'gym';

  final NfcManager? _nfc;
  final String? Function(NfcTag tag) _readText;
  final Duration timeout;
  final Duration demoDelay;

  Completer<CheckInResult>? _pending;
  Future<CheckInResult>? _running;
  bool _isDemo = false;

  /// Ξεκινά νέα αναμονή. Αν υπάρχει ήδη μία, την ακυρώνει πρώτα.
  Future<CheckInResult> scan() {
    cancel();
    final pending = _pending = Completer<CheckInResult>();
    return _running = _scan(pending, after: _running);
  }

  void cancel() => _finish(_pending, CheckInResult.cancelled);

  /// Δείχνει το σφάλμα στην επίδειξη. Σε κινητό με NFC δεν κάνει τίποτα.
  void failDemo() {
    if (_isDemo) _finish(_pending, CheckInResult.unreadable);
  }

  Future<CheckInResult> _scan(
    Completer<CheckInResult> pending, {
    Future<CheckInResult>? after,
  }) async {
    // Η προηγούμενη αναμονή πρέπει να κλείσει το NFC πριν ανοίξει ξανά.
    await after;
    if (pending.isCompleted) return pending.future;

    final nfc = _nfc ?? NfcManager.instance;
    Timer? timer;
    var started = false;
    try {
      switch (await nfc.checkAvailability()) {
        case NfcAvailability.unsupported:
          _isDemo = true;
          timer = Timer(
            demoDelay,
            () => _finish(pending, CheckInResult.success),
          );
          return await pending.future;
        case NfcAvailability.disabled:
          _finish(pending, CheckInResult.nfcDisabled);
        case NfcAvailability.enabled:
          break;
      }
      if (pending.isCompleted) return await pending.future;

      timer = Timer(timeout, () => _finish(pending, CheckInResult.timedOut));
      started = true;
      await nfc.startSession(
        pollingOptions: {NfcPollingOption.iso14443},
        // Μόνη ανάδραση είναι η δόνηση της εφαρμογής.
        noPlatformSoundsAndroid: true,
        onDiscovered: (tag) => _finish(pending, _check(tag)),
      );
      return await pending.future;
    } catch (error) {
      debugPrint('NFC: $error');
      _finish(pending, CheckInResult.unreadable);
      return await pending.future;
    } finally {
      timer?.cancel();
      if (started) await _stop(nfc);
    }
  }

  CheckInResult _check(NfcTag tag) {
    try {
      return _readText(tag)?.trim().toLowerCase() == gymText
          ? CheckInResult.success
          : CheckInResult.unreadable;
    } catch (error) {
      debugPrint('NFC: $error');
      return CheckInResult.unreadable;
    }
  }

  static void _finish(Completer<CheckInResult>? pending, CheckInResult result) {
    if (pending != null && !pending.isCompleted) pending.complete(result);
  }

  static Future<void> _stop(NfcManager nfc) async {
    try {
      await nfc.stopSession();
    } catch (error) {
      debugPrint('NFC: $error');
    }
  }
}

/// Το κείμενο που είναι γραμμένο στο tag, ή null αν δεν έχει.
String? readTagText(NfcTag tag) {
  final message = NdefAndroid.from(tag)?.cachedNdefMessage;
  return message == null ? null : ndefText(message);
}

/// Το πρώτο κείμενο (NDEF Text record) του μηνύματος.
///
/// Μορφή: ένα byte κατάστασης (bit 7: UTF-16, bits 0-5: μήκος κωδικού
/// γλώσσας), ο κωδικός γλώσσας (π.χ. "en") και μετά το κείμενο.
String? ndefText(NdefMessage message) {
  for (final record in message.records) {
    final isText = record.typeNameFormat == TypeNameFormat.wellKnown &&
        listEquals(record.type, const [0x54]); // "T"
    final payload = record.payload;
    if (!isText || payload.isEmpty) continue;

    final start = 1 + (payload.first & 0x3F);
    final isUtf16 = payload.first & 0x80 != 0;
    if (isUtf16 || start > payload.length) continue;
    return utf8.decode(payload.sublist(start), allowMalformed: true);
  }
  return null;
}
