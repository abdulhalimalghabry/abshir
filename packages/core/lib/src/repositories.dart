import 'cart.dart';
import 'catalog.dart';
import 'geo.dart';
import 'money.dart';
import 'order.dart';
import 'result.dart';

/// Repository contracts. The fake implementations (packages/data) and the
/// Firebase implementations (later) both satisfy these, so swapping the data
/// layer changes no screen code.

abstract interface class ZoneRepository {
  Future<List<Zone>> activeZones();
  Future<Zone?> resolve(GeoPoint point);
}

abstract interface class CatalogRepository {
  /// Stores near [from], open ones first, then by distance.
  Stream<List<StoreListing>> watchNearby({required String zoneId, required GeoPoint from});
  Future<Result<StoreListing>> listing(String storeId, GeoPoint from);
  Future<Result<Menu>> menu(String storeId);
  Future<List<String>> cuisines(String zoneId);
}

/// Server-priced checkout summary (architecture §4 `checkout.quote`).
class Quote {
  const Quote({required this.id, required this.pricing, required this.etaMinutes, this.warnings = const []});
  final String id;
  final Pricing pricing;
  final int etaMinutes;
  final List<String> warnings;
}

abstract interface class CheckoutRepository {
  Future<Result<Quote>> quote({required Cart cart, required DeliveryAddress address, required DeliveryMode mode});

  Future<Result<String>> placeOrder({
    required String quoteId,
    required Cart cart,
    required DeliveryAddress address,
    required DeliveryMode mode,
    required PaymentMethod method,
    required String idempotencyKey,
    String? note,
  });
}

abstract interface class OrderRepository {
  Stream<Order?> watch(String orderId);
  Stream<List<Order>> watchCustomerOrders(String customerId);
  Future<Result<void>> cancelByCustomer(String orderId, String reason);
}

abstract interface class StoreOrderRepository {
  Stream<List<Order>> watchBoard(String storeId);
  Future<Result<void>> accept(String orderId, {required int prepMinutes});
  Future<Result<void>> reject(String orderId, {required String reason});
  Future<Result<void>> markReady(String orderId);
}

class DeliveryOffer {
  const DeliveryOffer({
    required this.id,
    required this.order,
    required this.fee,
    required this.expiresAt,
    required this.toStoreKm,
    required this.toCustomerKm,
  });
  final String id;
  final Order order;
  final Money fee;
  final DateTime expiresAt;
  final double toStoreKm;
  final double toCustomerKm;
}

abstract interface class RiderRepository {
  Stream<bool> watchOnline();
  Future<Result<void>> setOnline(bool online);
  Stream<List<DeliveryOffer>> watchOffers();
  Future<Result<String>> respondOffer(String offerId, {required bool accept});
  Stream<Order?> watchActiveJob();
  Future<Result<void>> advance(String orderId, DeliveryStatus to, {String? pin});
}
