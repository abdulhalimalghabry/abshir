import 'package:abshir_ui_gallery/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('gallery renders every section without layout errors at ${scale}x text', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 3000 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const GalleryApp(useBrandFonts: false));
      if (scale != 1.0) {
        await tester.tap(find.byTooltip('Text size'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('${scale}x').last);
      }
      await tester.pump(const Duration(milliseconds: 500));

      final listFinder = find.byType(Scrollable).first;
      for (final title in ['Buttons', 'Store cards', 'Tracking', 'Feedback']) {
        await tester.scrollUntilVisible(find.text(title), 400, scrollable: listFinder);
        expect(find.text(title), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('interactive controls have semantic labels', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const GalleryApp(useBrandFonts: false));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
