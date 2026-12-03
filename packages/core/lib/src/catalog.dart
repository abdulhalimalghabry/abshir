import 'package:meta/meta.dart';

import 'geo.dart';
import 'money.dart';

enum Country { ke, et }

@immutable
class Zone {
  const Zone({
    required this.id,
    required this.name,
    required this.country,
    required this.currency,
    required this.phonePrefix,
    required this.center,
    required this.radiusKm,
    required this.deliveryBase,
    required this.deliveryPerKm,
    required this.serviceFeePct,
  });

  final String id;
  final String name;
  final Country country;
  final Currency currency;
  final String phonePrefix;
  final GeoPoint center;

  /// v1 simplification of the zone polygon (architecture §3.1): a circle.
  final double radiusKm;
  final Money deliveryBase;
  final Money deliveryPerKm;
  final num serviceFeePct;

  bool contains(GeoPoint p) => center.distanceKmTo(p) <= radiusKm;
}

enum StoreStatus { open, busy, closed }

enum DeliveryMode { platform, merchant, pickup }

@immutable
class Store {
  const Store({
    required this.id,
    required this.zoneId,
    required this.name,
    required this.cuisines,
    required this.location,
    required this.addressText,
    required this.status,
    required this.prepMinutes,
    required this.minOrder,
    required this.deliveryRadiusKm,
    this.rating = 0,
    this.ratingCount = 0,
    this.busyExtraMinutes = 0,
    this.opensAtLabel,
    this.deliveryModes = const {DeliveryMode.platform, DeliveryMode.pickup},
    this.promoLabels = const [],
    this.freeDelivery = false,
    this.imageAsset,
  });

  final String id;
  final String zoneId;
  final String name;
  final List<String> cuisines;
  final GeoPoint location;
  final String addressText;
  final StoreStatus status;
  final int prepMinutes;
  final int busyExtraMinutes;
  final Money minOrder;
  final double deliveryRadiusKm;
  final double rating;
  final int ratingCount;

  /// Shown when closed, e.g. "18:00". Server decides open/closed (architecture §5).
  final String? opensAtLabel;
  final Set<DeliveryMode> deliveryModes;
  final List<String> promoLabels;
  final bool freeDelivery;
  final String? imageAsset;

  bool get isNew => ratingCount == 0;
  bool get acceptsOrders => status != StoreStatus.closed;
  int get effectivePrepMinutes => prepMinutes + (status == StoreStatus.busy ? busyExtraMinutes : 0);
}

/// A store as seen from one delivery address: distance, fee and ETA range.
@immutable
class StoreListing {
  const StoreListing({
    required this.store,
    required this.distanceKm,
    required this.deliveryFee,
    required this.etaMin,
    required this.etaMax,
  });

  final Store store;
  final double distanceKm;
  final Money deliveryFee;
  final int etaMin;
  final int etaMax;

  bool get inRadius => distanceKm <= store.deliveryRadiusKm;
}

@immutable
class MenuCategory {
  const MenuCategory({required this.id, required this.name, required this.sort});
  final String id;
  final String name;
  final int sort;
}

@immutable
class ModifierOption {
  const ModifierOption({required this.id, required this.name, required this.price, this.isAvailable = true});
  final String id;
  final String name;
  final Money price;
  final bool isAvailable;
}

@immutable
class ModifierGroup {
  const ModifierGroup({
    required this.id,
    required this.name,
    required this.options,
    this.required = false,
    this.min = 0,
    this.max = 1,
  });

  final String id;
  final String name;
  final bool required;
  final int min;
  final int max;
  final List<ModifierOption> options;

  bool get isSingleChoice => max == 1;

  /// Null when the selection is valid, otherwise a failure code.
  String? validate(Set<String> selectedOptionIds) {
    final n = selectedOptionIds.where((id) => options.any((o) => o.id == id)).length;
    final effectiveMin = required ? (min < 1 ? 1 : min) : min;
    if (n < effectiveMin) return 'MODIFIER_REQUIRED';
    if (n > max) return 'MODIFIER_TOO_MANY';
    return null;
  }
}

@immutable
class MenuItem {
  const MenuItem({
    required this.id,
    required this.storeId,
    required this.categoryId,
    required this.name,
    required this.price,
    this.description = '',
    this.isAvailable = true,
    this.modifierGroups = const [],
    this.popular = false,
    this.originalPrice,
    this.imageAsset,
  });

  final String id;
  final String storeId;
  final String categoryId;
  final String name;
  final String description;
  final Money price;

  /// Set when the item is discounted: the struck-out price.
  final Money? originalPrice;
  final bool isAvailable;
  final List<ModifierGroup> modifierGroups;
  final bool popular;
  final String? imageAsset;

  bool get hasOptions => modifierGroups.isNotEmpty;
  int? get discountPercent => originalPrice == null || originalPrice!.minor == 0
      ? null
      : (100 - price.minor * 100 / originalPrice!.minor).round();
}

@immutable
class Menu {
  const Menu({required this.categories, required this.items});
  final List<MenuCategory> categories;
  final List<MenuItem> items;

  List<MenuItem> itemsIn(String categoryId) => items.where((i) => i.categoryId == categoryId).toList();
}
