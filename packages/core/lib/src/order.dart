import 'package:meta/meta.dart';

import 'catalog.dart';
import 'geo.dart';
import 'money.dart';

/// Order lifecycle (restaurant side). architecture.md §3.3.
enum OrderStatus { pendingPayment, placed, preparing, ready, completed, cancelled }

/// Courier leg, independent of [OrderStatus].
enum DeliveryStatus { none, searching, assigned, atStore, pickedUp, atCustomer, delivered }

enum PaymentMethod { cod, mpesa, chapa, wallet }

enum Actor { customer, store, rider, system, admin }

/// The legal order-status transitions and who may make them.
/// The server enforces this table; the apps use it to decide which buttons to show.
abstract final class OrderTransitions {
  static const Map<OrderStatus, Map<OrderStatus, Set<Actor>>> table = {
    OrderStatus.pendingPayment: {
      OrderStatus.placed: {Actor.system},
      OrderStatus.cancelled: {Actor.customer, Actor.system, Actor.admin},
    },
    OrderStatus.placed: {
      OrderStatus.preparing: {Actor.store, Actor.system}, // system = auto-accept
      OrderStatus.cancelled: {Actor.customer, Actor.store, Actor.system, Actor.admin},
    },
    OrderStatus.preparing: {
      OrderStatus.ready: {Actor.store},
      OrderStatus.cancelled: {Actor.system, Actor.admin},
    },
    OrderStatus.ready: {
      OrderStatus.completed: {Actor.system, Actor.store, Actor.admin}, // system on delivery; store for pickup/merchant
      OrderStatus.cancelled: {Actor.admin},
    },
    OrderStatus.completed: {},
    OrderStatus.cancelled: {},
  };

  static bool canTransition(OrderStatus from, OrderStatus to, Actor actor) =>
      table[from]?[to]?.contains(actor) ?? false;

  static bool isTerminal(OrderStatus s) => table[s]!.isEmpty;
}

abstract final class DeliveryTransitions {
  static const Map<DeliveryStatus, Set<DeliveryStatus>> next = {
    DeliveryStatus.none: {DeliveryStatus.searching},
    DeliveryStatus.searching: {DeliveryStatus.assigned},
    DeliveryStatus.assigned: {DeliveryStatus.atStore, DeliveryStatus.searching}, // unassign before pickup
    DeliveryStatus.atStore: {DeliveryStatus.pickedUp, DeliveryStatus.searching},
    DeliveryStatus.pickedUp: {DeliveryStatus.atCustomer},
    DeliveryStatus.atCustomer: {DeliveryStatus.delivered},
    DeliveryStatus.delivered: {},
  };

  static bool canTransition(DeliveryStatus from, DeliveryStatus to) => next[from]?.contains(to) ?? false;
}

/// Steps the customer sees on the tracking screen (S24).
enum CustomerStep { placed, preparing, ready, onTheWay, delivered }

@immutable
class OrderLine {
  const OrderLine({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.options = const [],
    this.note,
  });

  final String itemId;
  final String name;
  final int quantity;
  final Money unitPrice;
  final List<String> options;
  final String? note;

  Money get total => unitPrice * quantity;
}

@immutable
class Pricing {
  const Pricing({required this.subtotal, required this.deliveryFee, required this.serviceFee, required this.discount});

  final Money subtotal;
  final Money deliveryFee;
  final Money serviceFee;
  final Money discount;

  Money get total => subtotal + deliveryFee + serviceFee - discount;
}

@immutable
class DeliveryAddress {
  const DeliveryAddress({
    required this.location,
    required this.landmark,
    this.label = 'home',
    this.directions = '',
    this.phone = '',
  });

  final GeoPoint location;
  final String landmark;
  final String label;
  final String directions;
  final String phone;
}

@immutable
class RiderInfo {
  const RiderInfo({required this.id, required this.name, required this.vehicle, this.rating = 0, this.phone = ''});
  final String id;
  final String name;
  final String vehicle;
  final double rating;
  final String phone;
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.shortCode,
    required this.customerId,
    required this.customerName,
    required this.storeId,
    required this.storeName,
    required this.mode,
    required this.lines,
    required this.pricing,
    required this.paymentMethod,
    required this.address,
    required this.status,
    required this.deliveryStatus,
    required this.placedAt,
    required this.etaAt,
    this.prepMinutes = 15,
    this.rider,
    this.cancelReason,
    this.note,
    this.isLarge = false,
    this.acceptDeadline,
  });

  final String id;
  final String shortCode;
  final String customerId;
  final String customerName;
  final String storeId;
  final String storeName;
  final DeliveryMode mode;
  final List<OrderLine> lines;
  final Pricing pricing;
  final PaymentMethod paymentMethod;
  final DeliveryAddress address;
  final OrderStatus status;
  final DeliveryStatus deliveryStatus;
  final DateTime placedAt;
  final DateTime etaAt;
  final int prepMinutes;
  final RiderInfo? rider;
  final String? cancelReason;
  final String? note;
  final bool isLarge;
  final DateTime? acceptDeadline;

  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);
  bool get isActive => !OrderTransitions.isTerminal(status);

  CustomerStep get customerStep {
    if (status == OrderStatus.completed || deliveryStatus == DeliveryStatus.delivered) {
      return CustomerStep.delivered;
    }
    if (deliveryStatus == DeliveryStatus.pickedUp || deliveryStatus == DeliveryStatus.atCustomer) {
      return CustomerStep.onTheWay;
    }
    return switch (status) {
      OrderStatus.pendingPayment || OrderStatus.placed => CustomerStep.placed,
      OrderStatus.preparing => CustomerStep.preparing,
      OrderStatus.ready => CustomerStep.ready,
      _ => CustomerStep.placed,
    };
  }

  Order copyWith({
    OrderStatus? status,
    DeliveryStatus? deliveryStatus,
    RiderInfo? rider,
    String? cancelReason,
    int? prepMinutes,
    DateTime? etaAt,
  }) => Order(
    id: id,
    shortCode: shortCode,
    customerId: customerId,
    customerName: customerName,
    storeId: storeId,
    storeName: storeName,
    mode: mode,
    lines: lines,
    pricing: pricing,
    paymentMethod: paymentMethod,
    address: address,
    status: status ?? this.status,
    deliveryStatus: deliveryStatus ?? this.deliveryStatus,
    placedAt: placedAt,
    etaAt: etaAt ?? this.etaAt,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    rider: rider ?? this.rider,
    cancelReason: cancelReason ?? this.cancelReason,
    note: note,
    isLarge: isLarge,
    acceptDeadline: acceptDeadline,
  );
}
