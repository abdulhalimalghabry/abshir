import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';

enum AbButtonVariant { primary, secondary, tonal, dark, text, danger }

enum AbButtonSize { sm, md, lg }

/// components.md §3.1 AbButton.
class AbButton extends StatelessWidget {
  const AbButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AbButtonVariant.primary,
    this.size = AbButtonSize.lg,
    this.icon,
    this.trailing,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final AbButtonVariant variant;
  final AbButtonSize size;
  final IconData? icon;

  /// Extra trailing text, e.g. the countdown on an Accept button.
  final String? trailing;
  final bool loading;
  final bool expand;
  final String? semanticLabel;

  double get _height => switch (size) {
    AbButtonSize.sm => 36,
    AbButtonSize.md => 44,
    AbButtonSize.lg => 52,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border) = switch (variant) {
      AbButtonVariant.primary => (c.accent, c.onAccent, null),
      AbButtonVariant.secondary => (c.surface, c.text, c.borderStrong),
      AbButtonVariant.tonal => (c.accentContainer, c.onAccentContainer, null),
      AbButtonVariant.dark => (c.surfaceDark, c.onDark, null),
      AbButtonVariant.text => (Colors.transparent, c.accentText, null),
      AbButtonVariant.danger => (c.danger, c.onDanger, null),
    };
    final pressedBg = variant == AbButtonVariant.primary ? c.accentPressed : null;
    final enabled = onPressed != null && !loading;
    final textStyle = context.text.label.copyWith(color: fg);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(
            dimension: AbIconSize.md,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: AbIconSize.md, color: fg),
        if (loading || icon != null) const SizedBox(width: AbSpace.xs),
        Flexible(
          child: Text(label, style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AbSpace.xs),
          Text(trailing!, style: textStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Opacity(
        opacity: onPressed == null ? AbOpacity.disabled : 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: _height, minWidth: 88),
          child: TextButton(
            onPressed: enabled ? onPressed : null,
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.pressed) && pressedBg != null ? pressedBg : bg,
              ),
              foregroundColor: WidgetStatePropertyAll(fg),
              overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: AbOpacity.pressedOverlay)),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AbSpace.m)),
              minimumSize: WidgetStatePropertyAll(Size(88, _height)),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AbRadius.md),
                  side: border == null ? BorderSide.none : BorderSide(color: border, width: 1.5),
                ),
              ),
              side: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.focused) ? BorderSide(color: c.focus, width: 2) : null,
              ),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

enum AbIconButtonVariant { plain, filled, floating, scrim }

/// 48 dp hit area around a 32/40 visual (components.md §3.1).
class AbIconButton extends StatelessWidget {
  const AbIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = AbIconButtonVariant.plain,
    this.visualSize = 40,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AbIconButtonVariant variant;
  final double visualSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, shadow) = switch (variant) {
      AbIconButtonVariant.plain => (Colors.transparent, c.text, null),
      AbIconButtonVariant.filled => (c.accent, c.onAccent, null),
      AbIconButtonVariant.floating => (c.surface, c.text, AbShadows.raised),
      AbIconButtonVariant.scrim => (c.scrim.withValues(alpha: AbOpacity.scrim), c.onDark, null),
    };
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: AbLayout.minTouch,
          child: Center(
            child: Material(
              color: bg,
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Container(
                  width: visualSize,
                  height: visualSize,
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: shadow),
                  child: Icon(icon, color: fg, size: visualSize * 0.55),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ➕ on dish cards and menu rows. Turns into "− n +" once in the basket.
class AbAddControl extends StatelessWidget {
  const AbAddControl({
    super.key,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    required this.addLabel,
    required this.removeLabel,
    required this.quantityLabel,
  });

  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final String addLabel;
  final String removeLabel;
  final String quantityLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (quantity == 0) {
      return AbIconButton(
        icon: Icons.add_rounded,
        tooltip: addLabel,
        onPressed: onAdd,
        variant: AbIconButtonVariant.filled,
        visualSize: 32,
      );
    }
    return AnimatedContainer(
      duration: context.motion(AbDurations.fast),
      height: 32,
      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(AbRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PillButton(icon: Icons.remove_rounded, label: removeLabel, onTap: onRemove, color: c.onAccent),
          Semantics(
            label: quantityLabel,
            liveRegion: true,
            child: ExcludeSemantics(
              child: Text('$quantity', style: context.text.label.copyWith(color: c.onAccent)),
            ),
          ),
          _PillButton(icon: Icons.add_rounded, label: addLabel, onTap: onAdd, color: c.onAccent),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.icon, required this.label, required this.onTap, required this.color});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkResponse(
      onTap: onTap,
      radius: 20,
      child: SizedBox(
        width: 36,
        height: 32,
        child: Icon(icon, size: AbIconSize.md, color: color),
      ),
    ),
  );
}
