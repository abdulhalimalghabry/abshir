import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';
import 'buttons.dart';

/// Shimmering placeholder block. Static when the OS asks for less motion.
class AbSkeleton extends StatefulWidget {
  const AbSkeleton({super.key, this.width, this.height = 14, this.radius = AbRadius.xs});
  const AbSkeleton.box({super.key, this.width, required this.height}) : radius = AbRadius.md;

  final double? width;
  final double height;
  final double radius;

  @override
  State<AbSkeleton> createState() => _AbSkeletonState();
}

class _AbSkeletonState extends State<AbSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(c.surfaceSunken, c.border, _c.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

/// Shows [skeleton] only if loading lasts longer than 300 ms, to avoid flashes.
class AbDelayedSkeleton extends StatefulWidget {
  const AbDelayedSkeleton({super.key, required this.skeleton});
  final Widget skeleton;

  @override
  State<AbDelayedSkeleton> createState() => _AbDelayedSkeletonState();
}

class _AbDelayedSkeletonState extends State<AbDelayedSkeleton> {
  bool _show = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 300), () => mounted ? setState(() => _show = true) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _show ? widget.skeleton : const SizedBox.shrink();
}

class AbEmptyState extends StatelessWidget {
  const AbEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AbSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: c.accentContainer, shape: BoxShape.circle),
              child: Icon(icon, size: 48, color: c.onAccentContainer),
            ),
            const SizedBox(height: AbSpace.m),
            Text(title, style: context.text.titleMd, textAlign: TextAlign.center),
            const SizedBox(height: AbSpace.xs),
            Text(
              body,
              style: context.text.body.copyWith(color: c.textMuted),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AbSpace.l),
              AbButton(label: actionLabel!, onPressed: onAction, size: AbButtonSize.md),
            ],
          ],
        ),
      ),
    );
  }
}

class AbErrorState extends StatelessWidget {
  const AbErrorState({
    super.key,
    required this.title,
    required this.body,
    required this.retryLabel,
    required this.onRetry,
    this.inline = false,
  });

  final String title;
  final String body;
  final String retryLabel;
  final VoidCallback onRetry;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (inline) {
      return Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(AbSpace.s),
          decoration: BoxDecoration(color: c.dangerContainer, borderRadius: BorderRadius.circular(AbRadius.md)),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: c.onDangerContainer),
              const SizedBox(width: AbSpace.xs),
              Expanded(
                child: Text(body, style: context.text.bodySm.copyWith(color: c.onDangerContainer)),
              ),
              AbButton(label: retryLabel, onPressed: onRetry, variant: AbButtonVariant.text, size: AbButtonSize.sm),
            ],
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      child: AbEmptyState(
        icon: Icons.wifi_tethering_error_rounded,
        title: title,
        body: body,
        actionLabel: retryLabel,
        onAction: onRetry,
      ),
    );
  }
}

/// Full-width offline strip. [loud] is the partner-app version (danger, persistent).
class AbOfflineBanner extends StatelessWidget {
  const AbOfflineBanner({super.key, required this.message, this.loud = false, this.onRetry, this.retryLabel});
  final String message;
  final bool loud;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = loud ? c.danger : c.surfaceDark;
    final fg = loud ? c.onDanger : c.onDark;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: bg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AbSpace.m, vertical: AbSpace.xs),
          child: Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: fg, size: AbIconSize.md),
              const SizedBox(width: AbSpace.xs),
              Expanded(
                child: Text(message, style: context.text.bodySm.copyWith(color: fg)),
              ),
              if (onRetry != null && retryLabel != null)
                TextButton(
                  onPressed: onRetry,
                  child: Text(retryLabel!, style: context.text.label.copyWith(color: loud ? fg : c.secondary)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AbTipBanner extends StatelessWidget {
  const AbTipBanner({super.key, required this.message, this.onDismiss, this.dismissLabel = 'Dismiss'});
  final String message;
  final VoidCallback? onDismiss;
  final String dismissLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(AbSpace.s, AbSpace.xs, AbSpace.xxs, AbSpace.xs),
      decoration: BoxDecoration(color: c.infoContainer, borderRadius: BorderRadius.circular(AbRadius.md)),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: c.onInfoContainer, size: AbIconSize.md),
          const SizedBox(width: AbSpace.xs),
          Expanded(
            child: Text(message, style: context.text.bodySm.copyWith(color: c.onInfoContainer)),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: dismissLabel,
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, color: c.onInfoContainer, size: AbIconSize.md),
            ),
        ],
      ),
    );
  }
}

enum AbSnackTone { info, success, error }

void showAbSnackbar(
  BuildContext context,
  String message, {
  AbSnackTone tone = AbSnackTone.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final c = context.colors;
  final (bg, fg) = switch (tone) {
    AbSnackTone.error => (c.dangerContainer, c.onDangerContainer),
    _ => (c.surfaceDark, c.onDark),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: bg,
        duration: Duration(seconds: actionLabel == null ? 4 : 8),
        content: Row(
          children: [
            if (tone == AbSnackTone.success) ...[
              Icon(Icons.check_circle_rounded, color: c.secondary, size: AbIconSize.md),
              const SizedBox(width: AbSpace.xs),
            ],
            Expanded(
              child: Text(message, style: context.text.body.copyWith(color: fg)),
            ),
          ],
        ),
        action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}

/// Modal bottom sheet with the house shape and a semantic title.
Future<T?> showAbSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AbSpace.m, 0, AbSpace.m, AbSpace.s),
            child: Semantics(header: true, child: Text(title, style: ctx.text.titleLg)),
          ),
          Flexible(child: builder(ctx)),
        ],
      ),
    ),
  );
}
