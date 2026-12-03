import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_page.dart';
import 'screens.dart';

/// Routes follow docs/architecture.md §7.1. Every screen in the inventory has
/// a route; unbuilt screens render AbComingSoonPage with their screen ID.
GoRoute _stub(String path, ScreenSpec spec, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  builder: (_, _) => AbComingSoonPage(spec: spec),
  routes: routes,
);

final _rootKey = GlobalKey<NavigatorState>();

GoRouter buildCustomerRouter() => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/home',
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(),
    body: AbEmptyState(
      icon: Icons.explore_off_rounded,
      title: AbL10n.of(context).screenNotFound,
      body: state.uri.toString(),
      actionLabel: AbL10n.of(context).navHome,
      onAction: () => context.go('/home'),
    ),
  ),
  routes: [
    _stub('/splash', S.s01),
    _stub('/welcome/language', S.s02),
    _stub('/welcome/intro', S.s03),
    _stub('/auth/phone', S.s04),
    _stub('/auth/otp', S.s05),
    _stub('/auth/profile', S.s06),
    _stub('/location/permission', S.s07),
    _stub('/address/pick', S.s08),
    _stub('/address/details', S.s09),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _CustomerShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const HomePage(),
              routes: [
                _stub('campaign/:campaignId', S.s11, routes: [_stub('terms', S.s39)]),
                _stub('category/:categoryId', S.s15),
                _stub('notifications', S.s36),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (_, _) => const AbComingSoonPage(spec: S.s12),
              routes: [
                _stub('results', S.s13, routes: [_stub('filters', S.s14)]),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (_, _) => const AbComingSoonPage(spec: S.s25),
              routes: [
                _stub(':orderId', S.s26, routes: [_stub('rate', S.s27), _stub('help', S.s29)]),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/account',
              builder: (_, _) => const AbComingSoonPage(spec: S.s31),
              routes: [
                _stub('addresses', S.s32),
                _stub('wallet', S.s33),
                _stub('vouchers', S.s34),
                _stub('favourites', S.s35),
                _stub('settings', S.s37, routes: [_stub('delete', S.s38)]),
                _stub('help', S.s28, routes: [_stub('ticket/:ticketId', S.s30)]),
                _stub('invite', S.s44),
              ],
            ),
          ],
        ),
      ],
    ),
    _stub('/store/:storeId', S.s16, routes: [_stub('item/:itemId', S.s17)]),
    _stub('/cart', S.s18),
    _stub('/checkout', S.s19, routes: [_stub('payment', S.s20), _stub('vouchers', S.s21)]),
    _stub('/pay/:orderId', S.s22),
    _stub('/order/:orderId/placed', S.s23),
    _stub('/order/:orderId/track', S.s24),
    _stub('/outside-area', S.s41),
    _stub('/update', S.s43),
  ],
);

class _CustomerShell extends StatelessWidget {
  const _CustomerShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AbL10n.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.navHome,
          ),
          NavigationDestination(icon: const Icon(Icons.search_rounded), label: l.navSearch),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l.navOrders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l.navAccount,
          ),
        ],
      ),
    );
  }
}
