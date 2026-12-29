import 'dart:typed_data';

import 'package:code_pavlos/theme/app_colors.dart';
import 'package:code_pavlos/widgets/lock_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpIcon(WidgetTester tester) => tester.pumpWidget(
        const MaterialApp(
          home: ColoredBox(
            color: Colors.white,
            child: Center(child: RepaintBoundary(child: LockIcon())),
          ),
        ),
      );

  testWidgets('είναι 24×24 και έχει όνομα για τον αναγνώστη οθόνης',
      (tester) async {
    await pumpIcon(tester);
    expect(tester.getSize(find.byType(LockIcon)), const Size(24, 24));
    expect(find.bySemanticsLabel('Κλειδωμένο'), findsOneWidget);
  });

  testWidgets('το σώμα είναι γεμάτο, κρίκος και κλειδαρότρυπα ανοιχτά',
      (tester) async {
    await pumpIcon(tester);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(LockIcon),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    late ByteData data;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      data = (await image.toByteData())!;
      image.dispose();
    });
    int pixel(int x, int y) => data.getUint32((y * 24 + x) * 4);
    final argb = AppColors.textMuted.toARGB32();
    final muted = ((argb & 0xFFFFFF) << 8) | (argb >> 24); // σε RGBA

    expect(pixel(7, 16), muted, reason: 'σώμα');
    expect(pixel(12, 3), muted, reason: 'κρίκος');
    expect(pixel(12, 8), 0, reason: 'άνοιγμα κρίκου');
    expect(pixel(12, 15), 0, reason: 'κλειδαρότρυπα');
    expect(pixel(1, 1), 0, reason: 'έξω από το σχήμα');
  });
}
