import 'package:abshir_rider/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('rider can go online and offline', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AbshirRiderApp(useBrandFonts: false)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Go online'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Go offline'), findsOneWidget);
  });
}
