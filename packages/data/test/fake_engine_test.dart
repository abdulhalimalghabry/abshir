import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_data/abshir_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final store = Seed.stores.firstWhere((s) => s.id == 'ke-1');
  final menu = Seed.menuFor(store);
  final rice = menu.items.firstWhere((i) => i.name == 'Chicken pilau');
  final home = DeliveryAddress(location: Seed.keCenter, landmark: 'Green gate by the church');

  Cart cartOf(int qty) => const Cart.empty(Currency.kes).add(CartLine(item: rice, quantity: qty));

  test('quote rejects carts under the minimum order', () async {
    final e = FakeOrderEngine();
    // 1 × KES 450 is above the KES 300 minimum.
    expect(await e.quote(cart: cartOf(1), address: home, mode: DeliveryMode.platform), isA<Ok<Quote>>());
    // 1 × KES 60 chai is not.
    final chai = menu.items.firstWhere((i) => i.name == 'Chai masala');
    final small = await e.quote(
      cart: const Cart.empty(Currency.kes).add(CartLine(item: chai, quantity: 1)),
      address: home,
      mode: DeliveryMode.platform,
    );
    expect((small as Err).failure.code, FailureCodes.belowMinimum);
  });

  test('quote blocks closed stores and cross-zone addresses', () async {
    final e = FakeOrderEngine();
    final closed = Seed.stores.firstWhere((s) => s.status == StoreStatus.closed);
    final item = Seed.menuFor(closed).items.first;
    final r1 = await e.quote(
      cart: const Cart.empty(Currency.kes).add(CartLine(item: item, quantity: 2)),
      address: home,
      mode: DeliveryMode.platform,
    );
    expect((r1 as Err).failure.code, FailureCodes.storeClosed);

    final far = DeliveryAddress(location: const GeoPoint(2.0, 38.0), landmark: 'Far away');
    final r2 = await e.quote(cart: cartOf(2), address: far, mode: DeliveryMode.platform);
    expect((r2 as Err).failure.code, FailureCodes.crossZone);
  });

  test('full happy path: place, accept, offer, pick up, deliver with PIN', () async {
    final e = FakeOrderEngine();
    final q = (await e.quote(cart: cartOf(2), address: home, mode: DeliveryMode.platform)) as Ok<Quote>;
    final placed = await e.placeOrder(
      quoteId: q.value.id,
      cart: cartOf(2),
      address: home,
      mode: DeliveryMode.platform,
      method: PaymentMethod.cod,
      idempotencyKey: 'k1',
    );
    final id = (placed as Ok<String>).value;

    // Same idempotency key returns the same order without creating another.
    final again = await e.placeOrder(
      quoteId: 'stale',
      cart: cartOf(2),
      address: home,
      mode: DeliveryMode.platform,
      method: PaymentMethod.cod,
      idempotencyKey: 'k1',
    );
    expect((again as Ok<String>).value, id);

    expect(await e.accept(id, prepMinutes: 15), isA<Ok<void>>());
    await e.setOnline(true);
    final offers = await e.watchOffers().first;
    expect(offers, hasLength(1));
    expect(await e.respondOffer(offers.single.id, accept: true), isA<Ok<String>>());

    await e.advance(id, DeliveryStatus.atStore);
    final early = await e.advance(id, DeliveryStatus.pickedUp);
    expect((early as Err).failure.code, 'ORDER_NOT_READY');

    await e.markReady(id);
    expect(await e.advance(id, DeliveryStatus.pickedUp), isA<Ok<void>>());
    await e.advance(id, DeliveryStatus.atCustomer);

    final wrong = await e.advance(id, DeliveryStatus.delivered, pin: '0000');
    expect((wrong as Err).failure.code, FailureCodes.pinWrong);
    expect(await e.advance(id, DeliveryStatus.delivered, pin: e.pinFor(id)), isA<Ok<void>>());

    final done = await e.watch(id).first;
    expect(done!.status, OrderStatus.completed);
    expect(done.customerStep, CustomerStep.delivered);
  });

  test('customer cannot cancel after the store accepts', () async {
    final e = FakeOrderEngine();
    final id = e.injectDemoOrder('ke-1');
    final o = await e.watch(id).first;
    expect(o!.customerId, 'walk-in');
    await e.accept(id, prepMinutes: 10);
    final r = await e.cancelByCustomer(id, 'changed mind');
    expect((r as Err).failure.code, FailureCodes.cancelNotAllowed);
  });

  test('catalog lists open stores first, then by distance', () async {
    final repo = FakeCatalogRepository(latency: Duration.zero);
    final list = await repo.watchNearby(zoneId: 'moyale-ke', from: Seed.keCenter).first;
    expect(list.first.store.status, StoreStatus.open);
    expect(list.last.store.status, StoreStatus.closed);
    expect(list.every((l) => l.store.zoneId == 'moyale-ke'), isTrue);
  });
}
