import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_peek/main_preview.dart';

void main() {
  // Widget assertions instead of a golden image: golden pixels differ
  // between Flutter versions/fonts (CI proved it), layout presence
  // is what this test must guarantee everywhere.
  testWidgets('preview home renders in phone frame', (tester) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PreviewApp());
    await tester.pumpAndSettle();
    expect(find.text('Flutter UI Peek — preview'), findsOneWidget);
    expect(find.text('Mm Shop — ပင်မ'), findsOneWidget);
    expect(find.text('Screen (manual register)'), findsOneWidget);
    expect(find.text('Device'), findsOneWidget);
  });

  testWidgets('all-devices grid renders every device frame', (tester) async {
    tester.view.physicalSize = const Size(1800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PreviewApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('All devices'));
    await tester.pumpAndSettle();
    for (final d in devices) {
      expect(find.text(d.name), findsWidgets);
    }
  });
}
