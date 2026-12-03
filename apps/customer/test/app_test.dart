import 'package:abshir_customer/main.dart';
import 'package:abshir_data/abshir_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app({FakeCatalogRepository? catalog}) => ProviderScope(
  overrides: [if (catalog != null) catalogRepositoryProvider.overrideWithValue(catalog)],
  child: const AbshirCustomerApp(useBrandFonts: false),
);

void main() {
  testWidgets('home loads nearby restaurants, open ones first', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump();
    expect(find.text('Restaurants near you'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mama Zawadi Kitchen'), findsOneWidget);
    expect(find.text('Gadaa Traditional Kitchen'), findsNothing, reason: 'Ethiopian zone store must not show in Kenya');
  });

  testWidgets('a one-off network failure recovers on its own (provider retry)', (tester) async {
    await tester.pumpWidget(app(catalog: FakeCatalogRepository(latency: Duration.zero, failNext: true)));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Sunrise Grill House'), findsOneWidget);
  });

  testWidgets('a persistent outage shows the error state, and Retry recovers', (tester) async {
    final catalog = FakeCatalogRepository(latency: Duration.zero, failAlways: true);
    await tester.pumpWidget(app(catalog: catalog));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Try again'), findsOneWidget);
    catalog.failAlways = false;
    await tester.tap(find.text('Try again'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sunrise Grill House'), findsOneWidget);
    // Let Riverpod's pending retry timer finish so the test ends cleanly.
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('tabs and unbuilt screens route to labelled placeholders', (tester) async {
    await tester.pumpWidget(app());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Orders'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('S25'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Mama Zawadi Kitchen'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('S16'), findsOneWidget);
  });
}
