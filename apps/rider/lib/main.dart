import 'package:abshir_data/abshir_data.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Rider screen inventory
abstract final class D {
  static const d01 = ScreenSpec('D01', 'Welcome', 'Join or sign in.');
  static const d02 = ScreenSpec('D02', 'Sign in', 'Phone and code.');
  static const d03 = ScreenSpec('D03', 'Apply to ride', 'Details, vehicle and documents.');
  static const d04 = ScreenSpec('D04', 'Application status', 'Pending, approved or needs documents.');
  static const d05 = ScreenSpec('D05', 'Training', 'Courses to pass before your first delivery.');
  static const d06 = ScreenSpec('D06', 'Lesson & quiz', 'Learn and pass the test.');
  static const d07 = ScreenSpec('D07', 'Home', 'Go online and receive delivery offers.');
  static const d08 = ScreenSpec('D08', 'Offer details', 'Distances, items and payment type.');
  static const d09 = ScreenSpec('D09', 'To the restaurant', 'Navigate to pickup.');
  static const d10 = ScreenSpec('D10', 'Pickup', 'Check items and confirm pickup.');
  static const d11 = ScreenSpec('D11', 'To the customer', 'Navigate to drop-off.');
  static const d12 = ScreenSpec('D12', 'Hand over', 'Enter the customer code, collect cash.');
  static const d13 = ScreenSpec('D13', 'Report an issue', 'Problems during a delivery.');
  static const d14 = ScreenSpec('D14', 'Support', 'Chat with the Abshir team.');
  static const d15 = ScreenSpec('D15', 'Earnings', 'What you earned.');
  static const d16 = ScreenSpec('D16', 'Withdraw', 'Cash out to mobile money.');
  static const d17 = ScreenSpec('D17', 'Rewards', 'Incentive programmes.');
  static const d18 = ScreenSpec('D18', 'Performance', 'Service quality and reminders.');
  static const d19 = ScreenSpec('D19', 'Appeals', 'Contest a reminder.');
  static const d20 = ScreenSpec('D20', 'Delivery history', 'Past jobs.');
  static const d21 = ScreenSpec('D21', 'Settings', 'Profile, vehicle, language, account.');
  static const d22 = ScreenSpec('D22', 'Account paused', 'Why and for how long.');
  static const d23 = ScreenSpec('D23', 'Cash on hand', 'Cash collected and deposits.');
}

void main() => runApp(const ProviderScope(child: AbshirRiderApp()));

GoRoute _stub(String path, ScreenSpec spec, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  builder: (_, _) => AbComingSoonPage(spec: spec),
  routes: routes,
);

GoRouter buildRiderRouter() => GoRouter(
  initialLocation: '/home',
  routes: [
    _stub('/welcome', D.d01),
    _stub('/auth', D.d02),
    _stub('/apply', D.d03, routes: [_stub('status', D.d04)]),
    _stub('/training', D.d05, routes: [_stub(':courseId', D.d06)]),
    GoRoute(path: '/home', builder: (_, _) => const RiderHomePage(), routes: [_stub('offer/:offerId', D.d08)]),
    _stub('/job/:orderId/pickup', D.d09, routes: [_stub('confirm', D.d10)]),
    _stub('/job/:orderId/dropoff', D.d11, routes: [_stub('handover', D.d12)]),
    _stub('/job/:orderId/issue', D.d13, routes: [_stub('chat', D.d14)]),
    _stub('/income', D.d15, routes: [_stub('withdraw', D.d16)]),
    _stub('/rewards', D.d17),
    _stub('/performance', D.d18, routes: [_stub('appeals', D.d19)]),
    _stub('/history', D.d20),
    _stub('/cash', D.d23),
    _stub('/settings', D.d21),
    _stub('/suspended', D.d22),
  ],
);

class AbshirRiderApp extends StatefulWidget {
  const AbshirRiderApp({super.key, this.useBrandFonts = true});
  final bool useBrandFonts;

  @override
  State<AbshirRiderApp> createState() => _AbshirRiderAppState();
}

class _AbshirRiderAppState extends State<AbshirRiderApp> {
  late final GoRouter _router = buildRiderRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Abshir Rider',
    theme: AbTheme.light(useBrandFonts: widget.useBrandFonts),
    localizationsDelegates: AbL10n.localizationsDelegates,
    supportedLocales: AbL10n.supportedLocales,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
  );
}

final onlineProvider = StreamProvider<bool>((ref) => ref.watch(riderRepositoryProvider).watchOnline());

/// D07 — first slice: online toggle wired to the data layer and a drawer
/// reaching every rider screen. The map and offer sheet arrive in M1.
class RiderHomePage extends ConsumerWidget {
  const RiderHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AbL10n.of(context);
    final c = context.colors;
    final online = ref.watch(onlineProvider).value ?? false;
    final drawerItems = <(IconData, ScreenSpec, String)>[
      (Icons.account_balance_wallet_outlined, D.d15, '/income'),
      (Icons.payments_outlined, D.d23, '/cash'),
      (Icons.emoji_events_outlined, D.d17, '/rewards'),
      (Icons.speed_rounded, D.d18, '/performance'),
      (Icons.history_rounded, D.d20, '/history'),
      (Icons.school_outlined, D.d05, '/training'),
      (Icons.settings_outlined, D.d21, '/settings'),
    ];

    return Scaffold(
      backgroundColor: online ? c.surfaceDark : c.bg,
      appBar: AppBar(
        backgroundColor: online ? c.surfaceDark : c.surface,
        foregroundColor: online ? c.onDark : c.text,
        title: AbStatusDot(
          status: online ? AbStatus.online : AbStatus.offline,
          label: online ? l.statusOnline : l.statusOffline,
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(AbSpace.m),
                child: AbWordmark(name: l.appName, slogan: l.slogan, size: 22),
              ),
              for (final (icon, spec, path) in drawerItems)
                ListTile(leading: Icon(icon), title: Text(spec.title), onTap: () => context.push(path)),
            ],
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AbSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                online ? Icons.delivery_dining_rounded : Icons.bedtime_outlined,
                size: 72,
                color: online ? c.secondary : c.textMuted,
              ),
              const SizedBox(height: AbSpace.m),
              Text(
                online ? l.riderWaiting : l.riderOfflineHint,
                textAlign: TextAlign.center,
                style: context.text.titleMd.copyWith(color: online ? c.onDark : c.text),
              ),
              const SizedBox(height: AbSpace.xl),
              AbButton(
                label: online ? l.riderGoOffline : l.riderGoOnline,
                variant: online ? AbButtonVariant.secondary : AbButtonVariant.primary,
                icon: online ? Icons.power_settings_new_rounded : Icons.play_arrow_rounded,
                onPressed: () => ref.read(riderRepositoryProvider).setOnline(!online),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
