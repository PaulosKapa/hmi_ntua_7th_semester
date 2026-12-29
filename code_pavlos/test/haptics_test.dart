import 'package:code_pavlos/services/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('vibration');
  late List<MethodCall> vibrations;

  void mockDevice(WidgetTester tester, {bool hasVibrator = true}) {
    vibrations = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'hasVibrator') return hasVibrator;
        if (call.method == 'vibrate') vibrations.add(call);
        return null;
      },
    );
  }

  for (final (haptic, pulses) in [
    (Haptics.success, 1),
    (Haptics.unhealthy, 2),
    (Haptics.error, 3),
  ]) {
    testWidgets('${haptic.name}: $pulses παλμοί', (tester) async {
      mockDevice(tester);
      await haptic.play();
      final arguments = vibrations.single.arguments as Map;
      expect(arguments['pattern'], haptic.pattern);
      expect(arguments['intensities'], haptic.intensities);
      expect(haptic.intensities.where((i) => i > 0), hasLength(pulses));
      expect(haptic.pattern, hasLength(haptic.intensities.length));
    });
  }

  test('ο ελαφρύς παλμός είναι πιο αδύναμος και σύντομος από τον έντονο', () {
    expect(Haptics.success.pattern[1], lessThan(Haptics.unhealthy.pattern[1]));
    expect(
      Haptics.success.intensities[1],
      lessThan(Haptics.unhealthy.intensities[1]),
    );
  });

  testWidgets('χωρίς δονητή δεν κάνει τίποτα', (tester) async {
    mockDevice(tester, hasVibrator: false);
    await Haptics.error.play();
    expect(vibrations, isEmpty);
  });

  testWidgets('αν αποτύχει η δόνηση, η εφαρμογή συνεχίζει', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'error'),
    );
    await Haptics.success.play();
  });
}
