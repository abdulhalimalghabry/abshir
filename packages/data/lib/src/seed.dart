import 'package:abshir_core/abshir_core.dart';

/// Demo seed data for development. Restaurant names, dishes and prices are
/// invented placeholders for Moyale, not real businesses. Replace with real
/// partner data once restaurants sign up (M3).
abstract final class Seed {
  static const keCenter = GeoPoint(3.5167, 39.0555);
  static const etCenter = GeoPoint(3.5420, 39.0560);

  static final zones = <Zone>[
    Zone(
      id: 'moyale-ke',
      name: 'Moyale, Kenya',
      country: Country.ke,
      currency: Currency.kes,
      phonePrefix: '+254',
      center: keCenter,
      radiusKm: 6,
      deliveryBase: Money.major(50, Currency.kes),
      deliveryPerKm: Money.major(20, Currency.kes),
      serviceFeePct: 5,
    ),
    Zone(
      id: 'moyale-et',
      name: 'Moyale, Ethiopia',
      country: Country.et,
      currency: Currency.etb,
      phonePrefix: '+251',
      center: etCenter,
      radiusKm: 6,
      deliveryBase: Money.major(40, Currency.etb),
      deliveryPerKm: Money.major(15, Currency.etb),
      serviceFeePct: 5,
    ),
  ];

  static Money _k(int v) => Money.major(v, Currency.kes);
  static Money _e(int v) => Money.major(v, Currency.etb);

  static final stores = <Store>[
    Store(
      id: 'ke-1',
      zoneId: 'moyale-ke',
      name: 'Sunrise Grill House',
      cuisines: ['Grill', 'Kenyan'],
      location: const GeoPoint(3.5190, 39.0540),
      addressText: 'Near the main market',
      status: StoreStatus.open,
      prepMinutes: 20,
      minOrder: _k(300),
      deliveryRadiusKm: 5,
      rating: 4.6,
      ratingCount: 128,
      promoLabels: ['10% off over KES 1,500'],
    ),
    Store(
      id: 'ke-2',
      zoneId: 'moyale-ke',
      name: 'Mama Zawadi Kitchen',
      cuisines: ['Swahili', 'Home style'],
      location: const GeoPoint(3.5140, 39.0580),
      addressText: 'Behind the bus stage',
      status: StoreStatus.open,
      prepMinutes: 15,
      minOrder: _k(200),
      deliveryRadiusKm: 4,
      rating: 4.8,
      ratingCount: 342,
      freeDelivery: true,
    ),
    Store(
      id: 'ke-3',
      zoneId: 'moyale-ke',
      name: 'Oasis Juice & Snacks',
      cuisines: ['Juice', 'Snacks'],
      location: const GeoPoint(3.5175, 39.0600),
      addressText: 'Opposite the petrol station',
      status: StoreStatus.busy,
      busyExtraMinutes: 15,
      prepMinutes: 10,
      minOrder: _k(150),
      deliveryRadiusKm: 3,
      rating: 4.3,
      ratingCount: 76,
    ),
    Store(
      id: 'ke-4',
      zoneId: 'moyale-ke',
      name: 'Border Biryani Point',
      cuisines: ['Biryani', 'Pilau'],
      location: const GeoPoint(3.5100, 39.0500),
      addressText: 'Township road',
      status: StoreStatus.closed,
      opensAtLabel: '17:00',
      prepMinutes: 25,
      minOrder: _k(400),
      deliveryRadiusKm: 5,
      rating: 4.5,
      ratingCount: 51,
    ),
    Store(
      id: 'ke-5',
      zoneId: 'moyale-ke',
      name: 'Camel Milk Café',
      cuisines: ['Café', 'Breakfast'],
      location: const GeoPoint(3.5210, 39.0520),
      addressText: 'Next to the hospital gate',
      status: StoreStatus.open,
      prepMinutes: 10,
      minOrder: _k(100),
      deliveryRadiusKm: 4,
    ),
    Store(
      id: 'et-1',
      zoneId: 'moyale-et',
      name: 'Gadaa Traditional Kitchen',
      cuisines: ['Ethiopian', 'Tibs'],
      location: const GeoPoint(3.5440, 39.0545),
      addressText: 'Main road, near the square',
      status: StoreStatus.open,
      prepMinutes: 20,
      minOrder: _e(200),
      deliveryRadiusKm: 5,
      rating: 4.7,
      ratingCount: 210,
      promoLabels: ['Free drink over ETB 800'],
    ),
    Store(
      id: 'et-2',
      zoneId: 'moyale-et',
      name: 'Bunna Corner',
      cuisines: ['Coffee', 'Pastry'],
      location: const GeoPoint(3.5405, 39.0575),
      addressText: 'By the telecom office',
      status: StoreStatus.open,
      prepMinutes: 8,
      minOrder: _e(100),
      deliveryRadiusKm: 3,
      rating: 4.4,
      ratingCount: 95,
      freeDelivery: true,
    ),
    Store(
      id: 'et-3',
      zoneId: 'moyale-et',
      name: 'Highland Shiro House',
      cuisines: ['Ethiopian', 'Fasting food'],
      location: const GeoPoint(3.5460, 39.0590),
      addressText: 'Hill road',
      status: StoreStatus.open,
      prepMinutes: 18,
      minOrder: _e(150),
      deliveryRadiusKm: 5,
    ),
  ];

  static ModifierGroup _spice(Currency cur) => ModifierGroup(
    id: 'spice',
    name: 'Spice level',
    required: true,
    options: [
      ModifierOption(id: 'mild', name: 'Mild', price: Money.zero(cur)),
      ModifierOption(id: 'medium', name: 'Medium', price: Money.zero(cur)),
      ModifierOption(id: 'hot', name: 'Hot', price: Money.zero(cur)),
    ],
  );

  static ModifierGroup _extras(Currency cur, int price) => ModifierGroup(
    id: 'extras',
    name: 'Extras',
    max: 3,
    options: [
      ModifierOption(id: 'chapati', name: 'Extra chapati', price: Money.major(price, cur)),
      ModifierOption(id: 'kachumbari', name: 'Kachumbari salad', price: Money.major(price, cur)),
      ModifierOption(id: 'avocado', name: 'Avocado', price: Money.major(price, cur), isAvailable: false),
    ],
  );

  /// Builds a small believable menu for any seeded store.
  static Menu menuFor(Store s) {
    final cur = s.minOrder.currency;
    Money p(int v) => Money.major(v, cur);
    final et = cur == Currency.etb;
    final cats = [
      const MenuCategory(id: 'mains', name: 'Mains', sort: 0),
      const MenuCategory(id: 'sides', name: 'Sides', sort: 1),
      const MenuCategory(id: 'drinks', name: 'Drinks', sort: 2),
    ];
    final items = <MenuItem>[
      MenuItem(
        id: '${s.id}-m1',
        storeId: s.id,
        categoryId: 'mains',
        name: et ? 'Beef tibs with injera' : 'Nyama choma (half kilo)',
        description: et ? 'Pan-fried beef, onions and peppers.' : 'Charcoal-grilled goat, served with kachumbari.',
        price: p(et ? 450 : 750),
        popular: true,
        modifierGroups: [_spice(cur)],
      ),
      MenuItem(
        id: '${s.id}-m2',
        storeId: s.id,
        categoryId: 'mains',
        name: et ? 'Shiro wat' : 'Chicken pilau',
        description: et ? 'Spiced chickpea stew.' : 'Spiced rice with tender chicken.',
        price: p(et ? 250 : 450),
        originalPrice: p(et ? 300 : 520),
        modifierGroups: [_extras(cur, et ? 30 : 50)],
      ),
      MenuItem(
        id: '${s.id}-m3',
        storeId: s.id,
        categoryId: 'mains',
        name: et ? 'Firfir' : 'Beef stew & chapati',
        description: 'A filling everyday plate.',
        price: p(et ? 220 : 380),
      ),
      MenuItem(
        id: '${s.id}-m4',
        storeId: s.id,
        categoryId: 'mains',
        name: et ? 'Kitfo (special)' : 'Fish fry',
        description: 'Available most days.',
        price: p(et ? 520 : 650),
        isAvailable: false,
      ),
      MenuItem(id: '${s.id}-s1', storeId: s.id, categoryId: 'sides', name: 'Chips', price: p(et ? 90 : 150)),
      MenuItem(id: '${s.id}-s2', storeId: s.id, categoryId: 'sides', name: 'Sambusa (2 pcs)', price: p(et ? 60 : 100)),
      MenuItem(
        id: '${s.id}-d1',
        storeId: s.id,
        categoryId: 'drinks',
        name: 'Fresh mango juice',
        price: p(et ? 80 : 150),
      ),
      MenuItem(
        id: '${s.id}-d2',
        storeId: s.id,
        categoryId: 'drinks',
        name: et ? 'Buna (coffee)' : 'Chai masala',
        price: p(et ? 40 : 60),
        popular: true,
      ),
    ];
    return Menu(categories: cats, items: items);
  }
}
