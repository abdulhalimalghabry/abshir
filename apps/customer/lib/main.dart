import 'package:abshir_data/abshir_data.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [
        // Demo mode: the fake restaurant and rider progress orders by themselves.
        fakeEngineProvider.overrideWith((ref) {
          final e = FakeOrderEngine(autoProgress: true);
          ref.onDispose(e.dispose);
          return e;
        }),
      ],
      child: const AbshirCustomerApp(),
    ),
  );
}

class AbshirCustomerApp extends StatefulWidget {
  const AbshirCustomerApp({super.key, this.useBrandFonts = true});
  final bool useBrandFonts;

  @override
  State<AbshirCustomerApp> createState() => _AbshirCustomerAppState();
}

class _AbshirCustomerAppState extends State<AbshirCustomerApp> {
  late final GoRouter _router = buildCustomerRouter();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AbL10n.of(context).appName,
    theme: AbTheme.light(useBrandFonts: widget.useBrandFonts),
    localizationsDelegates: AbL10n.localizationsDelegates,
    supportedLocales: AbL10n.supportedLocales,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
  );
}
