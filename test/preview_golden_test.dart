import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_peek/main_preview.dart';

void main() {
  testWidgets('preview home renders in phone frame', (tester) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PreviewApp());
    await tester.pumpAndSettle();
    expect(find.text('Flutter UI Peek — preview'), findsOneWidget);
    expect(find.text('Mm Shop — ပင်မ'), findsOneWidget);
    await expectLater(
      find.byType(PreviewApp),
      matchesGoldenFile('goldens/preview_home.png'),
    );
  });
}
