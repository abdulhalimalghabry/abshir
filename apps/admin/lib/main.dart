import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Ops console screen inventory
const adminScreens = <(String, IconData, ScreenSpec)>[
  ('/dashboard', Icons.dashboard_outlined, ScreenSpec('A02', 'Live dashboard', 'Open and late orders, riders online.')),
  ('/orders', Icons.receipt_long_outlined, ScreenSpec('A03', 'Orders', 'Search, reassign, cancel, refund.')),
  ('/dispatch', Icons.alt_route_rounded, ScreenSpec('A04', 'Dispatch', 'Manual assignment when auto-dispatch fails.')),
  (
    '/merchant-applications',
    Icons.how_to_reg_outlined,
    ScreenSpec('A05', 'Restaurant applications', 'Approve or reject.'),
  ),
  (
    '/restaurants',
    Icons.storefront_outlined,
    ScreenSpec('A06', 'Restaurants', 'Edit, suspend, commission, menu review.'),
  ),
  (
    '/rider-applications',
    Icons.badge_outlined,
    ScreenSpec('A07', 'Rider applications', 'Check documents and approve.'),
  ),
  ('/riders', Icons.delivery_dining_outlined, ScreenSpec('A08', 'Riders', 'Status, performance, cash on hand.')),
  (
    '/tickets',
    Icons.support_agent_rounded,
    ScreenSpec('A09', 'Support tickets', 'Customer, restaurant and rider tickets.'),
  ),
  ('/refunds', Icons.currency_exchange_rounded, ScreenSpec('A10', 'Refunds & disputes', 'Decide escalated cases.')),
  ('/promotions', Icons.local_offer_outlined, ScreenSpec('A11', 'Vouchers & campaigns', 'Offers and home banners.')),
  ('/zones', Icons.map_outlined, ScreenSpec('A12', 'Zones & fees', 'Delivery areas, fees, minimums.')),
  (
    '/payouts',
    Icons.account_balance_outlined,
    ScreenSpec('A13', 'Payouts', 'Restaurant settlements, rider withdrawals.'),
  ),
  ('/content', Icons.campaign_outlined, ScreenSpec('A14', 'Content & messages', 'Broadcasts, FAQs, legal pages.')),
  ('/config', Icons.tune_rounded, ScreenSpec('A15', 'Configuration', 'Feature flags and app versions.')),
];

void main() => runApp(const ProviderScope(child: AbshirAdminApp()));

GoRouter buildAdminRouter() => GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(
      path: '/login',
      builder: (_, _) =>
          const AbComingSoonPage(spec: ScreenSpec('A01', 'Staff sign-in', 'Email, password and 2-step code.')),
    ),
    ShellRoute(
      builder: (context, state, child) => _AdminShell(location: state.uri.path, child: child),
      routes: [
        for (final (path, _, spec) in adminScreens)
          GoRoute(
            path: path,
            builder: (_, _) => AbComingSoonPage(spec: spec, showAppBar: false),
          ),
      ],
    ),
  ],
);

class AbshirAdminApp extends StatefulWidget {
  const AbshirAdminApp({super.key, this.useBrandFonts = true});
  final bool useBrandFonts;

  @override
  State<AbshirAdminApp> createState() => _AbshirAdminAppState();
}

class _AbshirAdminAppState extends State<AbshirAdminApp> {
  late final GoRouter _router = buildAdminRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Abshir Admin',
    theme: AbTheme.light(useBrandFonts: widget.useBrandFonts),
    localizationsDelegates: AbL10n.localizationsDelegates,
    supportedLocales: AbL10n.supportedLocales,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
  );
}

class _AdminShell extends StatelessWidget {
  const _AdminShell({required this.location, required this.child});
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AbL10n.of(context);
    final index = adminScreens.indexWhere((s) => location.startsWith(s.$1)).clamp(0, adminScreens.length - 1);
    final wide = MediaQuery.sizeOf(context).width >= AbLayout.breakpointExpanded;
    return Scaffold(
      appBar: AppBar(title: AbWordmark(name: '${l.appName} Admin', size: 20)),
      body: Row(
        children: [
          NavigationRail(
            extended: wide,
            selectedIndex: index,
            labelType: wide ? NavigationRailLabelType.none : NavigationRailLabelType.selected,
            onDestinationSelected: (i) => context.go(adminScreens[i].$1),
            destinations: [
              for (final (_, icon, spec) in adminScreens)
                NavigationRailDestination(icon: Icon(icon), label: Text(spec.title)),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
