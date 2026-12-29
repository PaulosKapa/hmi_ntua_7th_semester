import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:code_pavlos/services/gym_check_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ndef_record/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';

/// NFC χωρίς συσκευή: το test αποφασίζει πότε πλησιάζει κάρτα.
class FakeNfc extends Fake implements NfcManager {
  FakeNfc({this.availability = NfcAvailability.enabled, this.startError});

  final NfcAvailability availability;
  final Object? startError;
  final List<String> calls = [];
  void Function(NfcTag tag)? _onDiscovered;

  bool get listening => _onDiscovered != null;

  void tap(String? text) => _onDiscovered!(NfcTag(data: text ?? ''));

  @override
  Future<NfcAvailability> checkAvailability() async => availability;

  @override
  Future<void> startSession({
    required Set<NfcPollingOption> pollingOptions,
    required void Function(NfcTag tag) onDiscovered,
    String? alertMessageIos,
    bool invalidateAfterFirstReadIos = true,
    void Function(Never)? onSessionErrorIos,
    bool noPlatformSoundsAndroid = false,
  }) async {
    calls.add('start');
    if (startError != null) throw startError!;
    _onDiscovered = onDiscovered;
  }

  @override
  Future<void> stopSession({
    String? alertMessageIos,
    String? errorMessageIos,
  }) async {
    calls.add('stop');
    _onDiscovered = null;
  }
}

NdefRecord textRecord(String text, {String language = 'en'}) => NdefRecord(
      typeNameFormat: TypeNameFormat.wellKnown,
      type: Uint8List.fromList([0x54]),
      identifier: Uint8List(0),
      payload: Uint8List.fromList(
        [language.length, ...ascii.encode(language), ...utf8.encode(text)],
      ),
    );

void main() {
  GymCheckIn checkIn(FakeNfc nfc) => GymCheckIn(
        nfc: nfc,
        // ignore: invalid_use_of_protected_member
        readText: (tag) => tag.data as String,
      );

  group('αποτέλεσμα', () {
    for (final (text, expected) in [
      ('Gym', CheckInResult.success),
      (' gym ', CheckInResult.success),
      ('Gymnasium', CheckInResult.unreadable),
      ('', CheckInResult.unreadable),
    ]) {
      testWidgets('κάρτα "$text": ${expected.name}', (tester) async {
        final nfc = FakeNfc();
        final result = checkIn(nfc).scan();
        await tester.pump();
        nfc.tap(text);
        expect(await result, expected);
        expect(nfc.calls, ['start', 'stop']);
      });
    }

    testWidgets('χωρίς κάρτα λήγει στο χρονικό όριο', (tester) async {
      final nfc = FakeNfc();
      CheckInResult? result;
      unawaited(checkIn(nfc).scan().then((r) => result = r));
      await tester.pump(const Duration(seconds: 19));
      expect(result, isNull);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(result, CheckInResult.timedOut);
      expect(nfc.listening, isFalse);
    });

    testWidgets('σφάλμα του NFC δεν ρίχνει την εφαρμογή', (tester) async {
      final nfc = FakeNfc(startError: StateError('nfc'));
      expect(await checkIn(nfc).scan(), CheckInResult.unreadable);
    });

    testWidgets('κλειστό NFC: ξεχωριστό αποτέλεσμα', (tester) async {
      final nfc = FakeNfc(availability: NfcAvailability.disabled);
      expect(await checkIn(nfc).scan(), CheckInResult.nfcDisabled);
      expect(nfc.calls, isEmpty);
    });
  });

  group('επίδειξη σε κινητό χωρίς NFC', () {
    testWidgets('επιτυχία μετά από 2 δευτερόλεπτα', (tester) async {
      final nfc = FakeNfc(availability: NfcAvailability.unsupported);
      CheckInResult? result;
      unawaited(checkIn(nfc).scan().then((r) => result = r));
      await tester.pump(const Duration(milliseconds: 1900));
      expect(result, isNull);
      await tester.pump(const Duration(milliseconds: 200));
      expect(result, CheckInResult.success);
      expect(nfc.calls, isEmpty);
    });

    testWidgets('σφάλμα με το failDemo, και μετά νέα προσπάθεια',
        (tester) async {
      final service =
          checkIn(FakeNfc(availability: NfcAvailability.unsupported));
      final first = service.scan();
      await tester.pump();
      service.failDemo();
      expect(await first, CheckInResult.unreadable);

      final second = service.scan();
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(await second, CheckInResult.success);
    });

    testWidgets('ακυρώνεται', (tester) async {
      final service =
          checkIn(FakeNfc(availability: NfcAvailability.unsupported));
      final result = service.scan();
      await tester.pump();
      service.cancel();
      expect(await result, CheckInResult.cancelled);
    });

    testWidgets('δεν υπάρχει σε κινητό με NFC', (tester) async {
      final nfc = FakeNfc();
      final service = checkIn(nfc);
      CheckInResult? result;
      final scan = service.scan().then((r) => result = r);
      await tester.pump();
      service.failDemo();
      await tester.pump(const Duration(seconds: 5));
      expect(result, isNull);
      nfc.tap('Gym');
      await scan;
      expect(result, CheckInResult.success);
    });
  });

  group('ακύρωση', () {
    testWidgets('σταματά το NFC', (tester) async {
      final nfc = FakeNfc();
      final service = checkIn(nfc);
      final result = service.scan();
      await tester.pump();
      service.cancel();
      expect(await result, CheckInResult.cancelled);
      expect(nfc.listening, isFalse);
    });

    testWidgets('πριν ξεκινήσει, δεν ανοίγει το NFC', (tester) async {
      final nfc = FakeNfc();
      final service = checkIn(nfc);
      final result = service.scan();
      service.cancel();
      expect(await result, CheckInResult.cancelled);
      expect(nfc.calls, isEmpty);
    });

    testWidgets('νέα προσπάθεια αμέσως μετά λειτουργεί κανονικά',
        (tester) async {
      final nfc = FakeNfc();
      final service = checkIn(nfc);
      final first = service.scan();
      await tester.pump();
      final second = service.scan();
      await tester.pump();
      expect(await first, CheckInResult.cancelled);
      expect(nfc.calls, ['start', 'stop', 'start']);
      nfc.tap('Gym');
      expect(await second, CheckInResult.success);
    });
  });

  group('κείμενο της κάρτας', () {
    test('διαβάζεται χωρίς τον κωδικό γλώσσας', () {
      expect(ndefText(NdefMessage(records: [textRecord('Gym')])), 'Gym');
      expect(
        ndefText(NdefMessage(records: [textRecord('Γυμ', language: 'el-GR')])),
        'Γυμ',
      );
    });

    test('αγνοεί ό,τι δεν είναι κείμενο', () {
      final uri = NdefRecord(
        typeNameFormat: TypeNameFormat.wellKnown,
        type: Uint8List.fromList([0x55]),
        identifier: Uint8List(0),
        payload: Uint8List.fromList([0, ...ascii.encode('Gym')]),
      );
      expect(ndefText(NdefMessage(records: [uri])), isNull);
      expect(
        ndefText(NdefMessage(records: [uri, textRecord('Gym')])),
        'Gym',
      );
    });
  });
}
