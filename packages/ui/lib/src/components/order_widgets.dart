import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';
import 'buttons.dart';
import 'chips.dart';

/// Vertical tracking stepper (S24). Derives steps from [Order.customerStep].
class AbOrderStepper extends StatelessWidget {
  const AbOrderStepper({super.key, required this.step, this.cancelled = false, this.pickup = false, this.delayedNote});
  final CustomerStep step;
  final bool cancelled;
  final bool pickup;
  final String? delayedNote;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    final labels = <CustomerStep, String>{
      CustomerStep.placed: l.stepPlaced,
      CustomerStep.preparing: l.stepPreparing,
      CustomerStep.ready: pickup ? l.stepReadyToCollect : l.stepReady,
      if (!pickup) CustomerStep.onTheWay: l.stepOnTheWay,
      CustomerStep.delivered: l.stepDelivered,
    };
    final steps = labels.keys.toList();
    final current = steps.indexOf(step).clamp(0, steps.length - 1);

    if (cancelled) {
      return Row(
        children: [
          Icon(Icons.cancel_rounded, color: c.danger),
          const SizedBox(width: AbSpace.xs),
          Flexible(
            child: Text(l.orderCancelled, style: t.titleSm.copyWith(color: c.danger)),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Semantics(
            label: l.stepSemantics(i + 1, steps.length, labels[steps[i]]!),
            selected: i == current,
            excludeSemantics: true,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        Container(
                          width: i == current ? 16 : 12,
                          height: i == current ? 16 : 12,
                          margin: EdgeInsets.only(top: i == current ? 2 : 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= current ? c.accentStrong : c.surface,
                            border: Border.all(color: i <= current ? c.accentStrong : c.borderStrong, width: 2),
                            boxShadow: i == current
                                ? [BoxShadow(color: c.accent.withValues(alpha: 0.35), blurRadius: 0, spreadRadius: 4)]
                                : null,
                          ),
                        ),
                        if (i < steps.length - 1)
                          Expanded(child: Container(width: 2, color: i < current ? c.accentStrong : c.border)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AbSpace.s),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AbSpace.m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labels[steps[i]]!,
                            style: i == current
                                ? t.titleSm
                                : t.body.copyWith(color: i < current ? c.text : c.textMuted),
                          ),
                          if (i == current && delayedNote != null)
                            Padding(
                              padding: const EdgeInsets.only(top: AbSpace.xxs),
                              child: AbTag(delayedNote!, tone: AbTagTone.warning),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The 4-digit hand-over code (Abshir addition).
class AbPinCodeDisplay extends StatelessWidget {
  const AbPinCodeDisplay({super.key, required this.pin});
  final String pin;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    return Container(
      padding: const EdgeInsets.all(AbSpace.m),
      decoration: BoxDecoration(color: c.secondaryContainer, borderRadius: BorderRadius.circular(AbRadius.lg)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.deliveryPinTitle, style: t.titleSm.copyWith(color: c.onSecondaryContainer)),
                const SizedBox(height: AbSpace.xxs),
                Text(l.deliveryPinHint, style: t.caption.copyWith(color: c.onSecondaryContainer)),
              ],
            ),
          ),
          const SizedBox(width: AbSpace.s),
          Semantics(
            label: pin.split('').join(' '),
            child: ExcludeSemantics(
              child: Text(pin, style: t.orderCode.copyWith(color: c.text, letterSpacing: 6)),
            ),
          ),
        ],
      ),
    );
  }
}

String formatCountdown(Duration d) {
  final s = d.inSeconds.clamp(0, 359999);
  return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Partner-app order card (R03). [onAccept]/[onReady] drive the footer button.
class AbPartnerOrderCard extends StatelessWidget {
  const AbPartnerOrderCard({
    super.key,
    required this.order,
    this.acceptRemaining,
    this.onAccept,
    this.onReady,
    this.onTap,
    this.ringing = false,
  });

  final Order order;
  final Duration? acceptRemaining;
  final VoidCallback? onAccept;
  final VoidCallback? onReady;
  final VoidCallback? onTap;
  final bool ringing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    final modeTag = switch (order.mode) {
      DeliveryMode.platform => AbTag(l.tagAbshirDelivery, tone: AbTagTone.info),
      DeliveryMode.merchant => AbTag(l.tagOwnDelivery),
      DeliveryMode.pickup => AbTag(l.tagPickup, tone: AbTagTone.accent),
    };
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AbRadius.lg),
        side: ringing ? BorderSide(color: c.accentStrong, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AbRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AbSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('#${order.shortCode}', style: t.orderCode),
              const SizedBox(height: AbSpace.xxs),
              Wrap(
                spacing: AbSpace.xxs,
                runSpacing: AbSpace.xxs,
                children: [
                  modeTag,
                  if (order.isLarge) AbTag(l.tagLargeOrder, tone: AbTagTone.warning),
                ],
              ),
              const SizedBox(height: AbSpace.xs),
              _line(
                context,
                Icons.receipt_long_rounded,
                l.orderItemsTotal(order.itemCount, order.pricing.total.format()),
              ),
              _line(context, Icons.timer_outlined, l.orderReadyIn(order.prepMinutes), color: c.accentText),
              if (order.mode == DeliveryMode.merchant) _line(context, Icons.place_outlined, order.address.landmark),
              if (onAccept != null || onReady != null) ...[
                const SizedBox(height: AbSpace.s),
                SizedBox(
                  width: double.infinity,
                  child: onAccept != null
                      ? AbButton(
                          label: l.orderAccept,
                          trailing: acceptRemaining == null ? null : formatCountdown(acceptRemaining!),
                          semanticLabel: acceptRemaining == null
                              ? null
                              : '${l.orderAccept}, ${l.expiresIn(formatCountdown(acceptRemaining!))}',
                          onPressed: onAccept,
                          size: AbButtonSize.md,
                          expand: true,
                        )
                      : AbButton(
                          label: l.orderMarkReady,
                          onPressed: onReady,
                          variant: AbButtonVariant.dark,
                          size: AbButtonSize.md,
                          expand: true,
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, String text, {Color? color}) => Padding(
    padding: const EdgeInsets.only(top: AbSpace.xxs),
    child: Row(
      children: [
        Icon(icon, size: AbIconSize.sm, color: color ?? context.colors.textMuted),
        const SizedBox(width: AbSpace.xs),
        Expanded(
          child: Text(text, style: context.text.bodySm.copyWith(color: color ?? context.colors.textMuted)),
        ),
      ],
    ),
  );
}
