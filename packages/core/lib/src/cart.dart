import 'package:meta/meta.dart';

import 'catalog.dart';
import 'money.dart';

@immutable
class CartLine {
  const CartLine({required this.item, required this.quantity, this.selectedOptionIds = const {}, this.note});

  final MenuItem item;
  final int quantity;
  final Set<String> selectedOptionIds;
  final String? note;

  /// Lines with the same item, options and note merge into one.
  String get key {
    final opts = selectedOptionIds.toList()..sort();
    return '${item.id}|${opts.join(',')}|${note ?? ''}';
  }

  List<ModifierOption> get selectedOptions => [
    for (final g in item.modifierGroups)
      for (final o in g.options)
        if (selectedOptionIds.contains(o.id)) o,
  ];

  Money get unitPrice => selectedOptions.fold(item.price, (sum, o) => sum + o.price);
  Money get total => unitPrice * quantity;

  CartLine copyWith({int? quantity}) =>
      CartLine(item: item, quantity: quantity ?? this.quantity, selectedOptionIds: selectedOptionIds, note: note);
}

/// The local, single-store basket (architecture §3: carts live on the device,
/// re-priced by the server at checkout).
@immutable
class Cart {
  const Cart({required this.storeId, required this.currency, this.lines = const []});
  const Cart.empty(this.currency) : storeId = null, lines = const [];

  final String? storeId;
  final Currency currency;
  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (n, l) => n + l.quantity);
  Money get subtotal => lines.fold(Money.zero(currency), (sum, l) => sum + l.total);

  int quantityOf(String itemId) => lines.where((l) => l.item.id == itemId).fold(0, (n, l) => n + l.quantity);

  /// True when adding from [otherStoreId] would need the "replace basket?" dialog.
  bool conflictsWith(String otherStoreId) => storeId != null && storeId != otherStoreId && !isEmpty;

  Cart add(CartLine line) {
    if (conflictsWith(line.item.storeId)) {
      throw StateError('Cart holds items from another store');
    }
    final idx = lines.indexWhere((l) => l.key == line.key);
    final next = [...lines];
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(quantity: next[idx].quantity + line.quantity);
    } else {
      next.add(line);
    }
    return Cart(storeId: line.item.storeId, currency: currency, lines: next);
  }

  Cart setQuantity(String lineKey, int quantity) {
    final next = [
      for (final l in lines)
        if (l.key != lineKey) l else if (quantity > 0) l.copyWith(quantity: quantity),
    ];
    return next.isEmpty ? Cart.empty(currency) : Cart(storeId: storeId, currency: currency, lines: next);
  }

  /// Removes one unit of the most recently added line for [itemId].
  Cart decrement(String itemId) {
    final idx = lines.lastIndexWhere((l) => l.item.id == itemId);
    if (idx < 0) return this;
    return setQuantity(lines[idx].key, lines[idx].quantity - 1);
  }
}
