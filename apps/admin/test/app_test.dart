import 'package:abshir_admin/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('admin rail reaches every console screen', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: AbshirAdminApp(useBrandFonts: false)));
    await tester.pump(const Duration(milliseconds: 200));
    for (final (_, _, spec) in adminScreens) {
      await tester.tap(find.text(spec.title).first);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining(spec.id), findsOneWidget);
    }
  });
}
