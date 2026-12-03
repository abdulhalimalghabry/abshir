import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';

enum AbChipKind { filter, dropdown }

/// Pill chip: toggle filter or a dropdown that opens a sheet (components.md §3.5).
class AbChip extends StatelessWidget {
  const AbChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.kind = AbChipKind.filter,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final AbChipKind kind;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = c.text;
    return Semantics(
      button: true,
      selected: kind == AbChipKind.filter ? selected : null,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: AbLayout.minTouch,
        child: Center(
          child: Material(
            color: selected ? c.accentContainer : c.surface,
            shape: StadiumBorder(
              side: BorderSide(color: selected ? c.accentStrong : c.border, width: selected ? 1.5 : 1),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: AbSpace.s),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected && kind == AbChipKind.filter) ...[
                      Icon(Icons.check_rounded, size: AbIconSize.sm, color: fg),
                      const SizedBox(width: AbSpace.xxs),
                    ] else if (icon != null) ...[
                      Icon(icon, size: AbIconSize.sm, color: fg),
                      const SizedBox(width: AbSpace.xxs),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: context.text.labelSm.copyWith(color: fg),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (kind == AbChipKind.dropdown) ...[
                      const SizedBox(width: AbSpace.xxs),
                      Icon(Icons.expand_more_rounded, size: AbIconSize.sm, color: fg),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum AbTagTone { neutral, accent, success, warning, danger, info }

/// Small fixed-meaning label: "Free delivery", "Busy", "Large order"...
class AbTag extends StatelessWidget {
  const AbTag(this.label, {super.key, this.tone = AbTagTone.neutral, this.icon});

  final String label;
  final AbTagTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      AbTagTone.neutral => (c.surfaceSunken, c.textMuted),
      AbTagTone.accent => (c.accentContainer, c.onAccentContainer),
      AbTagTone.success => (c.successContainer, c.onSuccessContainer),
      AbTagTone.warning => (c.warningContainer, c.onWarningContainer),
      AbTagTone.danger => (c.dangerContainer, c.onDangerContainer),
      AbTagTone.info => (c.infoContainer, c.onInfoContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AbSpace.xs, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AbRadius.xs)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: AbSpace.xxs)],
          Flexible(
            child: Text(
              label,
              style: context.text.micro.copyWith(color: fg),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Promotion line on store cards ("20% off over KES 1,000").
class AbPromoTag extends StatelessWidget {
  const AbPromoTag(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => AbTag(label, tone: AbTagTone.warning, icon: Icons.local_offer_rounded);
}

/// Count badge (on-accent on accent), discount badge or alert dot.
class AbBadge extends StatelessWidget {
  const AbBadge.count(int count, {super.key}) : _text = count > 99 ? '99+' : '$count', _kind = 0;
  const AbBadge.discount(String text, {super.key}) : _text = text, _kind = 1;
  const AbBadge.dot({super.key}) : _text = '', _kind = 2;

  final String _text;
  final int _kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (_kind == 2) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c.danger, shape: BoxShape.circle),
      );
    }
    final (bg, fg) = _kind == 0 ? (c.accent, c.onAccent) : (c.secondary, c.onSecondary);
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: AbSpace.xxs + 1, vertical: 1),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AbRadius.pill)),
      child: Text(
        _text,
        textAlign: TextAlign.center,
        style: context.text.micro.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum AbStatus { open, busy, closed, online, offline }

/// ● + word. Colour is never the only signal (components.md §1 rule 7).
class AbStatusDot extends StatelessWidget {
  const AbStatusDot({super.key, required this.status, required this.label});
  final AbStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dot = switch (status) {
      AbStatus.open || AbStatus.online => c.success,
      AbStatus.busy => c.secondary,
      AbStatus.closed || AbStatus.offline => c.textSubtle,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: AbSpace.xs),
        Text(label, style: context.text.labelSm),
      ],
    );
  }
}
