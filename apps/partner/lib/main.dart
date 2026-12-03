import 'dart:async';

import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_data/abshir_data.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Partner (restaurant) screen inventory
abstract final class R {
  static const r01 = ScreenSpec('R01', 'Sign in', 'Staff login.');
  static const r02 = ScreenSpec('R02', 'Join Abshir', 'Apply as a restaurant.');
  static const r03 = ScreenSpec('R03', 'Orders', 'Run today\'s orders.');
  static const r04 = ScreenSpec('R04', 'Order details', 'The full ticket.');
  static const r05 = ScreenSpec('R05', 'Accept mode', 'Manual or automatic accept.');
  static const r07 = ScreenSpec('R07', 'Refunds', 'Handle refund requests.');
  static const r08 = ScreenSpec('R08', 'Refund decision', 'Approve, decline or appeal.');
  static const r09 = ScreenSpec('R09', 'Menu', 'Manage dishes and availability.');
  static const r10 = ScreenSpec('R10', 'Edit dish', 'Create or edit a dish.');
  static const r11 = ScreenSpec('R11', 'Options', 'Option groups such as size or extras.');
  static const r12 = ScreenSpec('R12', 'Menu sections', 'Order and rename sections.');
  static const r13 = ScreenSpec('R13', 'Preview menu', 'See the menu as customers do.');
  static const r14 = ScreenSpec('R14', 'Store', 'Today at a glance.');
  static const r15 = ScreenSpec('R15', 'Store status', 'Open, busy or closed.');
  static const r16 = ScreenSpec('R16', 'Insights', 'Sales and performance.');
  static const r17 = ScreenSpec('R17', 'More', 'Tools and help.');
  static const r18 = ScreenSpec('R18', 'Store settings', 'Profile, hours and delivery area.');
  static const r19 = ScreenSpec('R19', 'Reviews', 'Read and reply to reviews.');
  static const r20 = ScreenSpec('R20', 'Reports', 'Download statements.');
  static const r21 = ScreenSpec('R21', 'Learning', 'Guides for restaurant staff.');
  static const r22 = ScreenSpec('R22', 'Help', 'Support for restaurants.');
  static const r23 = ScreenSpec('R23', 'Notifications', 'System messages.');
  static const r24 = ScreenSpec('R24', 'Account', 'Who is signed in.');
  static const r25 = ScreenSpec('R25', 'Order history', 'Past orders.');
  static const r26 = ScreenSpec('R26', 'Promotions', 'Create discounts.');
}

const demoStoreId = 'ke-1';

void main() {
  final engine = FakeOrderEngine()
    ..injectDemoOrder(demoStoreId)
    ..injectDemoOrder(demoStoreId, mode: DeliveryMode.pickup, items: 2)
    ..injectDemoOrder(demoStoreId, mode: DeliveryMode.merchant, items: 12);
  runApp(ProviderScope(overrides: [fakeEngineProvider.overrideWithValue(engine)], child: const AbshirPartnerApp()));
}

GoRoute _stub(String path, ScreenSpec spec, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  builder: (_, _) => AbComingSoonPage(spec: spec),
  routes: routes,
);

GoRouter buildPartnerRouter() => GoRouter(
  initialLocation: '/orders',
  routes: [
    _stub('/auth', R.r01),
    _stub('/apply', R.r02),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _PartnerShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/orders',
              builder: (_, _) => const OrdersBoardPage(),
              routes: [
                _stub('history', R.r25),
                _stub('accept-mode', R.r05),
                _stub('refunds', R.r07, routes: [_stub(':refundId', R.r08)]),
                _stub(':orderId', R.r04),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/menu',
              builder: (_, _) => const AbComingSoonPage(spec: R.r09, showAppBar: false),
              routes: [
                _stub('item/:itemId', R.r10),
                _stub('options', R.r11),
                _stub('sections', R.r12),
                _stub('preview', R.r13),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/store',
              builder: (_, _) => const AbComingSoonPage(spec: R.r14, showAppBar: false),
              routes: [_stub('status', R.r15), _stub('notifications', R.r23), _stub('account', R.r24)],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/insights',
              builder: (_, _) => const AbComingSoonPage(spec: R.r16, showAppBar: false),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (_, _) => const AbComingSoonPage(spec: R.r17, showAppBar: false),
              routes: [
                _stub('settings', R.r18),
                _stub('reviews', R.r19),
                _stub('reports', R.r20),
                _stub('learning', R.r21),
                _stub('help', R.r22),
                _stub('promotions', R.r26),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

class AbshirPartnerApp extends StatefulWidget {
  const AbshirPartnerApp({super.key, this.useBrandFonts = true});
  final bool useBrandFonts;

  @override
  State<AbshirPartnerApp> createState() => _AbshirPartnerAppState();
}

class _AbshirPartnerAppState extends State<AbshirPartnerApp> {
  late final GoRouter _router = buildPartnerRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Abshir Partner',
    theme: AbTheme.light(useBrandFonts: widget.useBrandFonts),
    localizationsDelegates: AbL10n.localizationsDelegates,
    supportedLocales: AbL10n.supportedLocales,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
  );
}

class _PartnerShell extends ConsumerWidget {
  const _PartnerShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AbL10n.of(context);
    final newCount = ref.watch(boardProvider).value?.where((o) => o.status == OrderStatus.placed).length ?? 0;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: newCount > 0,
              label: Text('$newCount'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            label: l.navOrders,
          ),
          NavigationDestination(icon: const Icon(Icons.restaurant_menu_rounded), label: l.navMenu),
          NavigationDestination(icon: const Icon(Icons.storefront_outlined), label: l.navStore),
          NavigationDestination(icon: const Icon(Icons.insights_rounded), label: l.navInsights),
          NavigationDestination(icon: const Icon(Icons.grid_view_rounded), label: l.navMore),
        ],
      ),
    );
  }
}

final boardProvider = StreamProvider<List<Order>>(
  (ref) => ref.watch(storeOrderRepositoryProvider).watchBoard(demoStoreId),
);

/// R03 — first slice: live board grouped New / Preparing / Ready, Accept and
/// Mark ready wired to the data layer. Refund tab, alarm and order detail: M3.
class OrdersBoardPage extends ConsumerStatefulWidget {
  const OrdersBoardPage({super.key});

  @override
  ConsumerState<OrdersBoardPage> createState() => _OrdersBoardPageState();
}

class _OrdersBoardPageState extends ConsumerState<OrdersBoardPage> {
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AbL10n.of(context);
    final board = ref.watch(boardProvider);
    final repo = ref.read(storeOrderRepositoryProvider);
    final store = Seed.stores.firstWhere((s) => s.id == demoStoreId);

    List<Order> by(OrderStatus s) => board.value?.where((o) => o.status == s).toList() ?? const [];
    final tabs = [
      (l.partnerTabNew, by(OrderStatus.placed)),
      (l.partnerTabPreparing, by(OrderStatus.preparing)),
      (l.partnerTabReady, by(OrderStatus.ready)),
    ];

    Future<void> run(Future<Result<void>> Function() action) async {
      final r = await action();
      if (!context.mounted) return;
      if (r case Err(:final failure)) {
        showAbSnackbar(context, failure.code, tone: AbSnackTone.error);
      }
    }

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(store.name, style: context.text.titleMd),
              AbStatusDot(status: AbStatus.open, label: l.storeOpen),
            ],
          ),
          actions: [
            AbIconButton(
              icon: Icons.history_rounded,
              tooltip: R.r25.title,
              onPressed: () => context.go('/orders/history'),
            ),
            AbIconButton(
              icon: Icons.tune_rounded,
              tooltip: R.r05.title,
              onPressed: () => context.go('/orders/accept-mode'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              for (final (label, list) in tabs)
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label),
                      if (list.isNotEmpty) ...[const SizedBox(width: AbSpace.xs), AbBadge.count(list.length)],
                    ],
                  ),
                ),
            ],
          ),
        ),
        body: board.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => AbErrorState(
            title: l.errorGenericTitle,
            body: l.errorNetwork,
            retryLabel: l.actionRetry,
            onRetry: () => ref.invalidate(boardProvider),
          ),
          data: (_) => TabBarView(
            children: [
              for (final (i, (_, list)) in tabs.indexed)
                list.isEmpty
                    ? AbEmptyState(icon: Icons.inbox_outlined, title: l.partnerEmptyTitle, body: l.partnerEmptyBody)
                    : ListView.separated(
                        padding: const EdgeInsets.all(AbLayout.gutter),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AbSpace.s),
                        itemBuilder: (context, j) {
                          final o = list[j];
                          final remaining = o.acceptDeadline?.difference(DateTime.now());
                          return AbPartnerOrderCard(
                            order: o,
                            ringing: i == 0,
                            acceptRemaining: i == 0 ? remaining : null,
                            onAccept: i == 0 ? () => run(() => repo.accept(o.id, prepMinutes: o.prepMinutes)) : null,
                            onReady: i == 1 ? () => run(() => repo.markReady(o.id)) : null,
                            onTap: () => context.go('/orders/${o.id}'),
                          );
                        },
                      ),
            ],
          ),
        ),
      ),
    );
  }
}
