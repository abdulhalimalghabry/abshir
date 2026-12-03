import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import 'feedback.dart';

/// One screen from the screen inventory.
@immutable
class ScreenSpec {
  const ScreenSpec(this.id, this.title, this.purpose);
  final String id;
  final String title;
  final String purpose;
}

/// Placeholder for a routed screen that is not built yet. Shows its screen ID
/// so testers can map it back to the spec.
class AbComingSoonPage extends StatelessWidget {
  const AbComingSoonPage({super.key, required this.spec, this.showAppBar = true});
  final ScreenSpec spec;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l = AbL10n.of(context);
    final body = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AbEmptyState(icon: Icons.construction_rounded, title: l.comingSoonTitle, body: l.comingSoonBody),
        Text('${spec.id} · ${spec.title}', style: context.text.labelSm.copyWith(color: context.colors.textMuted)),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            spec.purpose,
            textAlign: TextAlign.center,
            style: context.text.caption.copyWith(color: context.colors.textSubtle),
          ),
        ),
      ],
    );
    return showAppBar
        ? Scaffold(
            appBar: AppBar(title: Text(spec.title)),
            body: body,
          )
        : body;
  }
}
