import 'package:code_pavlos/models/user_progress.dart';
import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/widgets/level_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpRing(WidgetTester tester, double progress, [Widget? child]) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: const ValueKey('capture'),
              child: LevelProgress(progress: progress, child: child),
            ),
          ),
        ),
      );

  /// Το χρώμα στη μέση του δαχτυλιδιού, σε ποσοστό του κύκλου από πάνω.
  Future<Color Function(double)> ringColors(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    final data = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = (await image.toByteData())!;
      image.dispose();
      return bytes;
    }))!;
    return (fraction) {
      final p = const Offset(100, 100) +
          Offset.fromDirection((fraction * 2 - 0.5) * 3.14159265, 90);
      final i = (p.dy.floor() * 200 + p.dx.floor()) * 4;
      return Color.fromARGB(
        data.getUint8(i + 3),
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
    };
  }

  testWidgets('120/200: γεμάτο ως το 60%, όπως στο Figma', (tester) async {
    await pumpRing(tester, 0.6);
    expect(tester.getSize(find.byType(LevelProgress)), const Size(200, 200));
    final colorAt = await ringColors(tester);
    expect(colorAt(0.02), AppColors.primary);
    expect(colorAt(0.58), AppColors.primary);
    expect(colorAt(0.62), AppColors.surface);
    expect(colorAt(0.98), AppColors.surface);
  });

  testWidgets('άδειο στο 0 και γεμάτο στο 1', (tester) async {
    await pumpRing(tester, 0);
    var colorAt = await ringColors(tester);
    for (final f in [0.02, 0.5, 0.98]) {
      expect(colorAt(f), AppColors.surface);
    }

    await pumpRing(tester, 1);
    colorAt = await ringColors(tester);
    for (final f in [0.0, 0.02, 0.5, 0.98]) {
      expect(colorAt(f), AppColors.primary);
    }
  });

  testWidgets('το περιεχόμενο μπαίνει στο κέντρο', (tester) async {
    const key = ValueKey('child');
    await pumpRing(tester, 0.6, const SizedBox.square(key: key, dimension: 140));
    expect(tester.getSize(find.byKey(key)), const Size(140, 140));
    expect(
      tester.getCenter(find.byKey(key)),
      tester.getCenter(find.byType(LevelProgress)),
    );
  });

  test('ετικέτα προόδου σε κάθε στάδιο', () async {
    SharedPreferences.setMockInitialValues({});
    final user = UserProgress();
    for (final (points, label) in [
      (0, 'ΣΤΑΔΙΟ 1 - 0/100 ΠΟΝΤΟΙ'),
      (120, 'ΣΤΑΔΙΟ 2 - 120/200 ΠΟΝΤΟΙ'),
      (140, 'ΣΤΑΔΙΟ 2 - 140/200 ΠΟΝΤΟΙ'),
      (200, 'ΣΤΑΔΙΟ 3 - 200/400 ΠΟΝΤΟΙ'),
      (400, 'ΣΤΑΔΙΟ 4 - 400 ΠΟΝΤΟΙ'),
      (450, 'ΣΤΑΔΙΟ 4 - 450 ΠΟΝΤΟΙ'),
    ]) {
      await user.setPoints(points);
      expect(user.progressLabel, label);
    }
    expect(user.progress, 1);
  });
}
