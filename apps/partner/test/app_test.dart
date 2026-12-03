import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_data/abshir_data.dart';
import 'package:abshir_partner/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('board lists new orders and Accept moves one to Preparing', (tester) async {
    final engine = FakeOrderEngine()
      ..injectDemoOrder(demoStoreId)
      ..injectDemoOrder(demoStoreId, mode: DeliveryMode.pickup);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fakeEngineProvider.overrideWithValue(engine)],
        child: const AbshirPartnerApp(useBrandFonts: false),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Accept'), findsNWidgets(2));
    await tester.tap(find.text('Accept').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Accept'), findsOneWidget);
    final board = await engine.watchBoard(demoStoreId).first;
    expect(board.where((o) => o.status == OrderStatus.preparing), hasLength(1));
  });
}
