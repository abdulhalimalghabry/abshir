import 'package:abshir_core/abshir_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('formats with grouping and only non-zero decimals', () {
      expect(Money.major(1450, Currency.kes).format(), 'KES 1,450');
      expect(const Money(145050, Currency.kes).format(), 'KES 1,450.50');
      expect(Money.major(320, Currency.etb).format(), 'ETB 320');
      expect(Money.major(1234567, Currency.kes).format(), 'KES 1,234,567');
    });

    test('refuses to mix currencies', () {
      expect(() => Money.major(1, Currency.kes) + Money.major(1, Currency.etb), throwsArgumentError);
    });

    test('percent rounds to the minor unit', () {
      expect(Money.major(999, Currency.kes).percent(5).minor, 4995);
    });
  });

  group('GeoPoint', () {
    test('distance between two Moyale points is plausible', () {
      const ke = GeoPoint(3.5167, 39.0500);
      const et = GeoPoint(3.5400, 39.0550);
      final d = ke.distanceKmTo(et);
      expect(d, greaterThan(2.0));
      expect(d, lessThan(3.5));
    });
  });

  group('ModifierGroup', () {
    final g = ModifierGroup(
      id: 'g',
      name: 'Size',
      required: true,
      options: [
        ModifierOption(id: 'a', name: 'Small', price: Money.zero(Currency.kes)),
        ModifierOption(id: 'b', name: 'Large', price: Money.major(100, Currency.kes)),
      ],
    );

    test('required group needs a choice', () {
      expect(g.validate({}), 'MODIFIER_REQUIRED');
      expect(g.validate({'a'}), isNull);
      expect(g.validate({'a', 'b'}), 'MODIFIER_TOO_MANY');
    });
  });

  group('Cart', () {
    final size = ModifierGroup(
      id: 'size',
      name: 'Size',
      options: [ModifierOption(id: 'big', name: 'Big', price: Money.major(50, Currency.kes))],
    );
    final tea = MenuItem(
      id: 'tea',
      storeId: 's1',
      categoryId: 'c',
      name: 'Tea',
      price: Money.major(60, Currency.kes),
      modifierGroups: [size],
    );
    final rice = MenuItem(
      id: 'rice',
      storeId: 's1',
      categoryId: 'c',
      name: 'Rice',
      price: Money.major(300, Currency.kes),
    );
    final other = MenuItem(id: 'x', storeId: 's2', categoryId: 'c', name: 'X', price: Money.major(10, Currency.kes));

    test('merges identical lines and prices options', () {
      var cart = const Cart.empty(Currency.kes);
      cart = cart.add(CartLine(item: tea, quantity: 1, selectedOptionIds: const {'big'}));
      cart = cart.add(CartLine(item: tea, quantity: 2, selectedOptionIds: const {'big'}));
      cart = cart.add(CartLine(item: rice, quantity: 1));
      expect(cart.lines, hasLength(2));
      expect(cart.itemCount, 4);
      expect(cart.subtotal, Money.major(3 * 110 + 300, Currency.kes));
    });

    test('flags a second store and empties when the last line goes', () {
      var cart = const Cart.empty(Currency.kes).add(CartLine(item: rice, quantity: 1));
      expect(cart.conflictsWith('s2'), isTrue);
      expect(() => cart.add(CartLine(item: other, quantity: 1)), throwsStateError);
      cart = cart.decrement('rice');
      expect(cart.isEmpty, isTrue);
      expect(cart.storeId, isNull);
    });
  });

  group('OrderTransitions', () {
    test('store accepts, customer cannot mark ready', () {
      expect(OrderTransitions.canTransition(OrderStatus.placed, OrderStatus.preparing, Actor.store), isTrue);
      expect(OrderTransitions.canTransition(OrderStatus.preparing, OrderStatus.ready, Actor.customer), isFalse);
    });

    test('customer may cancel only before the store accepts', () {
      expect(OrderTransitions.canTransition(OrderStatus.placed, OrderStatus.cancelled, Actor.customer), isTrue);
      expect(OrderTransitions.canTransition(OrderStatus.preparing, OrderStatus.cancelled, Actor.customer), isFalse);
    });

    test('terminal states have no exits', () {
      expect(OrderTransitions.isTerminal(OrderStatus.completed), isTrue);
      expect(OrderTransitions.isTerminal(OrderStatus.cancelled), isTrue);
    });

    test('rider cannot skip pickup', () {
      expect(DeliveryTransitions.canTransition(DeliveryStatus.atStore, DeliveryStatus.atCustomer), isFalse);
      expect(DeliveryTransitions.canTransition(DeliveryStatus.pickedUp, DeliveryStatus.atCustomer), isTrue);
    });
  });

  test('ETA estimate adds prep time to travel', () {
    expect(estimateEtaMinutes(straightLineKm: 0, prepMinutes: 15), 15);
    expect(estimateEtaMinutes(straightLineKm: 2, prepMinutes: 15), 23);
  });
}
