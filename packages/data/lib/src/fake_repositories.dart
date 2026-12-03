import 'dart:async';
import 'dart:math' as math;

import 'package:abshir_core/abshir_core.dart';

import 'seed.dart';

/// In-memory data layer with the same contracts the Firebase layer will use.
/// [latency] simulates the network so loading states are exercised.
class FakeZoneRepository implements ZoneRepository {
  FakeZoneRepository({this.latency = const Duration(milliseconds: 300)});
  final Duration latency;

  @override
  Future<List<Zone>> activeZones() async {
    await Future<void>.delayed(latency);
    return Seed.zones;
  }

  @override
  Future<Zone?> resolve(GeoPoint point) async {
    await Future<void>.delayed(latency);
    for (final z in Seed.zones) {
      if (z.contains(point)) return z;
    }
    return null;
  }
}

/// Pricing used by both the fake quote and the fake catalog. Mirrors
/// `checkout.quote` on the server (architecture §4).
Money deliveryFeeFor(Zone zone, Store store, double distanceKm) {
  if (store.freeDelivery) return Money.zero(zone.currency);
  return zone.deliveryBase + zone.deliveryPerKm * distanceKm.ceil();
}

StoreListing listingFor(Store s, GeoPoint from) {
  final zone = Seed.zones.firstWhere((z) => z.id == s.zoneId);
  final km = s.location.distanceKmTo(from);
  final eta = estimateEtaMinutes(straightLineKm: km, prepMinutes: s.effectivePrepMinutes);
  // "Free" stores still show the normal fee, struck out.
  final fee = s.freeDelivery ? zone.deliveryBase + zone.deliveryPerKm * km.ceil() : deliveryFeeFor(zone, s, km);
  return StoreListing(store: s, distanceKm: km, deliveryFee: fee, etaMin: eta, etaMax: eta + 10);
}

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    this.latency = const Duration(milliseconds: 500),
    this.failNext = false,
    this.failAlways = false,
  });
  final Duration latency;

  /// Set true to make the next call fail (a transient network error).
  bool failNext;

  /// Every call fails (a persistent outage).
  bool failAlways;

  @override
  Stream<List<StoreListing>> watchNearby({required String zoneId, required GeoPoint from}) async* {
    await Future<void>.delayed(latency);
    if (failNext || failAlways) {
      failNext = false;
      throw const NetworkFailure();
    }
    final list =
        [
          for (final s in Seed.stores)
            if (s.zoneId == zoneId) listingFor(s, from),
        ]..sort((a, b) {
          final byStatus = a.store.status.index.compareTo(b.store.status.index);
          return byStatus != 0 ? byStatus : a.distanceKm.compareTo(b.distanceKm);
        });
    yield list;
  }

  @override
  Future<Result<StoreListing>> listing(String storeId, GeoPoint from) async {
    await Future<void>.delayed(latency);
    final s = Seed.stores.where((s) => s.id == storeId).firstOrNull;
    return s == null ? const Err(NotFoundFailure()) : Ok(listingFor(s, from));
  }

  @override
  Future<Result<Menu>> menu(String storeId) async {
    await Future<void>.delayed(latency);
    final s = Seed.stores.where((s) => s.id == storeId).firstOrNull;
    return s == null ? const Err(NotFoundFailure()) : Ok(Seed.menuFor(s));
  }

  @override
  Future<List<String>> cuisines(String zoneId) async =>
      {for (final s in Seed.stores.where((s) => s.zoneId == zoneId)) ...s.cuisines}.toList()..sort();
}

/// One in-memory engine standing in for Firestore + Cloud Functions, so all
/// three apps' flows can be demoed on one device. Every status change goes
/// through [OrderTransitions] / [DeliveryTransitions], like the server will.
class FakeOrderEngine implements CheckoutRepository, OrderRepository, StoreOrderRepository, RiderRepository {
  FakeOrderEngine({this.customerId = 'demo-customer', this.riderId = 'demo-rider', this.autoProgress = false});

  final String customerId;
  final String riderId;

  /// Customer demo: the "restaurant" and "rider" act by themselves.
  final bool autoProgress;

  final _orders = <String, Order>{};
  final _pins = <String, String>{};
  final _quotes = <String, ({Pricing pricing, int eta})>{};
  final _idempotency = <String, String>{};
  final _offers = <String, DeliveryOffer>{};
  final _changes = StreamController<void>.broadcast();
  bool _online = false;
  int _counter = 1000;
  final _rand = math.Random(7);

  void _emit() => _changes.add(null);

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  String? pinFor(String orderId) => _pins[orderId];

  // ---------------- checkout ----------------
  @override
  Future<Result<Quote>> quote({
    required Cart cart,
    required DeliveryAddress address,
    required DeliveryMode mode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final store = Seed.stores.where((s) => s.id == cart.storeId).firstOrNull;
    if (store == null || cart.isEmpty) return const Err(ValidationFailure(FailureCodes.itemUnavailable));
    if (!store.acceptsOrders) return const Err(ValidationFailure(FailureCodes.storeClosed));
    final zone = Seed.zones.firstWhere((z) => z.id == store.zoneId);
    if (!zone.contains(address.location)) return const Err(ValidationFailure(FailureCodes.crossZone));
    final km = store.location.distanceKmTo(address.location);
    if (mode != DeliveryMode.pickup && km > store.deliveryRadiusKm) {
      return const Err(ValidationFailure(FailureCodes.outOfRadius));
    }
    if (cart.subtotal < store.minOrder) return const Err(ValidationFailure(FailureCodes.belowMinimum));
    for (final l in cart.lines) {
      if (!l.item.isAvailable) return const Err(ValidationFailure(FailureCodes.itemUnavailable));
    }
    final delivery = mode == DeliveryMode.pickup ? Money.zero(zone.currency) : deliveryFeeFor(zone, store, km);
    final service = cart.subtotal.percent(zone.serviceFeePct);
    final pricing = Pricing(
      subtotal: cart.subtotal,
      deliveryFee: delivery,
      serviceFee: service,
      discount: Money.zero(zone.currency),
    );
    final eta = estimateEtaMinutes(
      straightLineKm: mode == DeliveryMode.pickup ? 0 : km,
      prepMinutes: store.effectivePrepMinutes,
    );
    final id = 'q${_rand.nextInt(1 << 31)}';
    _quotes[id] = (pricing: pricing, eta: eta);
    return Ok(Quote(id: id, pricing: pricing, etaMinutes: eta));
  }

  @override
  Future<Result<String>> placeOrder({
    required String quoteId,
    required Cart cart,
    required DeliveryAddress address,
    required DeliveryMode mode,
    required PaymentMethod method,
    required String idempotencyKey,
    String? note,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final existing = _idempotency[idempotencyKey];
    if (existing != null) return Ok(existing);
    final q = _quotes.remove(quoteId);
    if (q == null) return const Err(ValidationFailure('QUOTE_EXPIRED'));
    final store = Seed.stores.firstWhere((s) => s.id == cart.storeId);
    final now = DateTime.now();
    final id = 'o${_counter + 1}';
    final order = Order(
      id: id,
      shortCode: '${store.zoneId == 'moyale-ke' ? 'KE' : 'ET'}-${++_counter}',
      customerId: customerId,
      customerName: 'Demo customer',
      storeId: store.id,
      storeName: store.name,
      mode: mode,
      lines: [
        for (final l in cart.lines)
          OrderLine(
            itemId: l.item.id,
            name: l.item.name,
            quantity: l.quantity,
            unitPrice: l.unitPrice,
            options: [for (final o in l.selectedOptions) o.name],
            note: l.note,
          ),
      ],
      pricing: q.pricing,
      paymentMethod: method,
      address: address,
      status: OrderStatus.placed,
      deliveryStatus: DeliveryStatus.none,
      placedAt: now,
      etaAt: now.add(Duration(minutes: q.eta)),
      prepMinutes: store.effectivePrepMinutes,
      note: note,
      isLarge: cart.itemCount >= 10,
      acceptDeadline: now.add(const Duration(minutes: 3)),
    );
    _orders[id] = order;
    _pins[id] = (1000 + _rand.nextInt(9000)).toString();
    _idempotency[idempotencyKey] = id;
    _emit();
    if (autoProgress) _simulate(id);
    return Ok(id);
  }

  // ---------------- customer ----------------
  @override
  Stream<Order?> watch(String orderId) => _watch(() => _orders[orderId]);

  @override
  Stream<List<Order>> watchCustomerOrders(String customerId) => _watch(
    () =>
        _orders.values.where((o) => o.customerId == customerId).toList()
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt)),
  );

  @override
  Future<Result<void>> cancelByCustomer(String orderId, String reason) async => _transition(
    orderId,
    OrderStatus.cancelled,
    Actor.customer,
    reason: reason,
    failCode: FailureCodes.cancelNotAllowed,
  );

  // ---------------- store ----------------
  @override
  Stream<List<Order>> watchBoard(String storeId) => _watch(
    () =>
        _orders.values.where((o) => o.storeId == storeId && o.isActive).toList()
          ..sort((a, b) => a.placedAt.compareTo(b.placedAt)),
  );

  @override
  Future<Result<void>> accept(String orderId, {required int prepMinutes}) async {
    final r = _transition(orderId, OrderStatus.preparing, Actor.store);
    if (r is Ok<void>) {
      final o = _orders[orderId]!;
      _orders[orderId] = o.copyWith(
        prepMinutes: prepMinutes,
        deliveryStatus: o.mode == DeliveryMode.platform ? DeliveryStatus.searching : DeliveryStatus.none,
      );
      if (o.mode == DeliveryMode.platform) _createOffer(orderId);
      _emit();
    }
    return r;
  }

  @override
  Future<Result<void>> reject(String orderId, {required String reason}) async =>
      _transition(orderId, OrderStatus.cancelled, Actor.store, reason: reason);

  @override
  Future<Result<void>> markReady(String orderId) async => _transition(orderId, OrderStatus.ready, Actor.store);

  /// Adds an incoming order for partner-app demos.
  String injectDemoOrder(String storeId, {DeliveryMode mode = DeliveryMode.platform, int items = 3}) {
    final store = Seed.stores.firstWhere((s) => s.id == storeId);
    final menu = Seed.menuFor(store);
    final item = menu.items.firstWhere((i) => i.isAvailable);
    final cur = store.minOrder.currency;
    final now = DateTime.now();
    final id = 'o${++_counter}';
    _orders[id] = Order(
      id: id,
      shortCode: '${store.zoneId == 'moyale-ke' ? 'KE' : 'ET'}-$_counter',
      customerId: 'walk-in',
      customerName: 'Customer',
      storeId: storeId,
      storeName: store.name,
      mode: mode,
      lines: [OrderLine(itemId: item.id, name: item.name, quantity: items, unitPrice: item.price)],
      pricing: Pricing(
        subtotal: item.price * items,
        deliveryFee: Money.major(80, cur),
        serviceFee: (item.price * items).percent(5),
        discount: Money.zero(cur),
      ),
      paymentMethod: PaymentMethod.cod,
      address: DeliveryAddress(location: store.location, landmark: 'Blue gate opposite the mosque'),
      status: OrderStatus.placed,
      deliveryStatus: DeliveryStatus.none,
      placedAt: now,
      etaAt: now.add(const Duration(minutes: 35)),
      prepMinutes: store.prepMinutes,
      isLarge: items >= 10,
      acceptDeadline: now.add(const Duration(minutes: 3)),
    );
    _pins[id] = '4821';
    _emit();
    return id;
  }

  // ---------------- rider ----------------
  @override
  Stream<bool> watchOnline() => _watch(() => _online);

  @override
  Future<Result<void>> setOnline(bool online) async {
    _online = online;
    _emit();
    return const Ok(null);
  }

  @override
  Stream<List<DeliveryOffer>> watchOffers() => _watch(
    () => _online ? _offers.values.where((o) => o.expiresAt.isAfter(DateTime.now())).toList() : <DeliveryOffer>[],
  );

  @override
  Future<Result<String>> respondOffer(String offerId, {required bool accept}) async {
    final offer = _offers.remove(offerId);
    if (offer == null) return const Err(ValidationFailure(FailureCodes.offerGone));
    if (!accept) {
      _emit();
      return Ok(offer.order.id);
    }
    final o = _orders[offer.order.id]!;
    if (!DeliveryTransitions.canTransition(o.deliveryStatus, DeliveryStatus.assigned)) {
      return const Err(ValidationFailure(FailureCodes.offerGone));
    }
    _orders[o.id] = o.copyWith(
      deliveryStatus: DeliveryStatus.assigned,
      rider: RiderInfo(id: riderId, name: 'Abdi', vehicle: 'Motorbike · KMFA 123X', rating: 4.9),
    );
    _emit();
    return Ok(o.id);
  }

  @override
  Stream<Order?> watchActiveJob() => _watch(
    () => _orders.values
        .where((o) => o.rider?.id == riderId && o.deliveryStatus != DeliveryStatus.delivered && o.isActive)
        .firstOrNull,
  );

  @override
  Future<Result<void>> advance(String orderId, DeliveryStatus to, {String? pin}) async {
    final o = _orders[orderId];
    if (o == null) return const Err(NotFoundFailure());
    if (!DeliveryTransitions.canTransition(o.deliveryStatus, to)) {
      return const Err(ValidationFailure(FailureCodes.invalidTransition));
    }
    if (to == DeliveryStatus.pickedUp && o.status != OrderStatus.ready) {
      return const Err(ValidationFailure('ORDER_NOT_READY'));
    }
    if (to == DeliveryStatus.delivered && pin != _pins[orderId]) {
      return const Err(ValidationFailure(FailureCodes.pinWrong));
    }
    var next = o.copyWith(deliveryStatus: to);
    if (to == DeliveryStatus.delivered) next = next.copyWith(status: OrderStatus.completed);
    _orders[orderId] = next;
    _emit();
    return const Ok(null);
  }

  // ---------------- internals ----------------
  Result<void> _transition(String orderId, OrderStatus to, Actor actor, {String? reason, String? failCode}) {
    final o = _orders[orderId];
    if (o == null) return const Err(NotFoundFailure());
    if (!OrderTransitions.canTransition(o.status, to, actor)) {
      return Err(ValidationFailure(failCode ?? FailureCodes.invalidTransition));
    }
    _orders[orderId] = o.copyWith(status: to, cancelReason: reason);
    _emit();
    return const Ok(null);
  }

  void _createOffer(String orderId) {
    final o = _orders[orderId]!;
    final store = Seed.stores.firstWhere((s) => s.id == o.storeId);
    final id = 'off-$orderId';
    _offers[id] = DeliveryOffer(
      id: id,
      order: o,
      fee: Money.major(store.zoneId == 'moyale-ke' ? 120 : 90, store.minOrder.currency),
      expiresAt: DateTime.now().add(const Duration(seconds: 45)),
      toStoreKm: 0.8,
      toCustomerKm: store.location.distanceKmTo(o.address.location),
    );
  }

  Future<void> _simulate(String id) async {
    Future<void> step(int s) => Future<void>.delayed(Duration(seconds: s));
    await step(4);
    await accept(id, prepMinutes: _orders[id]!.prepMinutes);
    if (_orders[id]!.mode == DeliveryMode.platform) {
      await step(2);
      await respondOffer('off-$id', accept: true);
    }
    await step(6);
    await markReady(id);
    if (_orders[id]!.mode != DeliveryMode.platform) return;
    await step(2);
    await advance(id, DeliveryStatus.atStore);
    await step(2);
    await advance(id, DeliveryStatus.pickedUp);
    await step(6);
    await advance(id, DeliveryStatus.atCustomer);
    await step(4);
    await advance(id, DeliveryStatus.delivered, pin: _pins[id]);
  }

  void dispose() => _changes.close();
}
