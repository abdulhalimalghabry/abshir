import 'package:abshir_core/abshir_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fake_repositories.dart';

/// Repository providers. Apps depend on these, never on concrete classes.
/// M1 overrides them with Firebase implementations in each app's main.dart
/// (`ProviderScope(overrides: [...])`); screens don't change.

final zoneRepositoryProvider = Provider<ZoneRepository>((ref) => FakeZoneRepository());

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => FakeCatalogRepository());

/// The fake engine backs checkout, orders, the store board and the rider in one
/// object. Each app overrides [fakeEngineProvider] to choose auto-progress.
final fakeEngineProvider = Provider<FakeOrderEngine>((ref) {
  final engine = FakeOrderEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) => ref.watch(fakeEngineProvider));
final orderRepositoryProvider = Provider<OrderRepository>((ref) => ref.watch(fakeEngineProvider));
final storeOrderRepositoryProvider = Provider<StoreOrderRepository>((ref) => ref.watch(fakeEngineProvider));
final riderRepositoryProvider = Provider<RiderRepository>((ref) => ref.watch(fakeEngineProvider));
