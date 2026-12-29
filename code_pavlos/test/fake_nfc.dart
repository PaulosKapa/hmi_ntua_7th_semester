import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/nfc_manager.dart';

/// NFC χωρίς συσκευή: το test αποφασίζει πότε πλησιάζει κάρτα.
class FakeNfc extends Fake implements NfcManager {
  FakeNfc({this.availability = NfcAvailability.enabled, this.startError});

  final NfcAvailability availability;
  final Object? startError;
  final List<String> calls = [];
  void Function(NfcTag tag)? _onDiscovered;

  bool get listening => _onDiscovered != null;

  void tap(String text) => _onDiscovered!(NfcTag(data: text));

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

/// Το κείμενο που έδωσε το test στο [FakeNfc.tap].
// ignore: invalid_use_of_protected_member
String fakeTagText(NfcTag tag) => tag.data as String;
