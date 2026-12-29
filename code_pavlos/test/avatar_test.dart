import 'dart:math' as math;

import 'package:code_pavlos/models/stage.dart';
import 'package:code_pavlos/widgets/avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpAvatar(WidgetTester tester, Stage stage, double size) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: const ValueKey('capture'),
              child: Avatar(stage: stage, size: size),
            ),
          ),
        ),
      );

  Future<List<int>> pixels(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('capture')),
    );
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = (await image.toByteData())!;
      image.dispose();
      return data.buffer.asUint8List().toList();
    }))!;
  }

  for (final size in [48.0, 140.0]) {
    testWidgets('έχει μέγεθος $size', (tester) async {
      await pumpAvatar(tester, Stage.active, size);
      expect(tester.getSize(find.byType(Avatar)), Size.square(size));
    });
  }

  for (final size in [48, 120, 140]) {
    testWidgets('το πλαίσιο είναι κύκλος στο $size', (tester) async {
      await pumpAvatar(tester, Stage.active, size.toDouble());
      final data = await pixels(tester);
      int alpha(int i) => data[(i * size + i) * 4 + 3];

      // Σημεία της διαγωνίου, λίγο έξω και λίγο μέσα από τον κύκλο.
      final edge = size / 2 * (1 - 1 / math.sqrt2);
      expect(alpha(edge.floor() - 2), 0);
      expect(alpha(edge.ceil() + 1), 255);
    });
  }

  testWidgets('κάθε στάδιο έχει διαφορετική εμφάνιση και όνομα',
      (tester) async {
    final images = <String>{};
    for (final stage in Stage.values) {
      await pumpAvatar(tester, stage, 120);
      expect(
        find.bySemanticsLabel('Χαρακτήρας: ${stage.title}'),
        findsOneWidget,
      );
      images.add((await pixels(tester)).join(','));
    }
    expect(images, hasLength(Stage.values.length));
  });
}
