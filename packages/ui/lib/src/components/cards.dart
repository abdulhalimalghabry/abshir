import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:flutter/material.dart';

import '../theme/ab_theme.dart';
import '../tokens/ab_tokens.g.dart';
import 'buttons.dart';
import 'chips.dart';

/// Image slot for food and store photos. Until Abshir has its own photography,
/// a tinted placeholder with a neutral icon stands in (never borrowed images).
class AbFoodImage extends StatelessWidget {
  const AbFoodImage({
    super.key,
    this.asset,
    this.width,
    this.height,
    this.icon = Icons.restaurant_rounded,
    this.dimmed = false,
  });
  final String? asset;
  final double? width;
  final double? height;
  final IconData icon;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget child = asset != null
        ? Image.asset(asset!, width: width, height: height, fit: BoxFit.cover)
        : Container(
            width: width,
            height: height,
            color: c.secondaryContainer,
            child: Icon(icon, color: c.onSecondaryContainer.withValues(alpha: 0.5), size: AbIconSize.xl),
          );
    if (dimmed) {
      child = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.33, 0.33, 0.33, 0, 0, //
          0.33, 0.33, 0.33, 0, 0, //
          0.33, 0.33, 0.33, 0, 0, //
          0, 0, 0, 0.6, 0,
        ]),
        child: child,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AbRadius.md),
      child: ExcludeSemantics(child: child),
    );
  }
}

class AbSectionHeader extends StatelessWidget {
  const AbSectionHeader({super.key, required this.title, this.actionLabel, this.onAction, this.ribbon = false});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool ribbon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (ribbon) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AbSpace.l, vertical: AbSpace.xxs + 2),
          decoration: BoxDecoration(color: c.secondary, borderRadius: BorderRadius.circular(AbRadius.pill)),
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.titleSm.copyWith(color: c.onSecondary)),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AbLayout.gutter),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: context.text.titleLg)),
          ),
          if (actionLabel != null)
            AbButton(label: actionLabel!, onPressed: onAction, variant: AbButtonVariant.text, size: AbButtonSize.sm),
        ],
      ),
    );
  }
}

String _km(double km) => km < 10 ? km.toStringAsFixed(1) : km.toStringAsFixed(0);

/// components.md §3.4 StoreCard (list-row variant).
class AbStoreCard extends StatelessWidget {
  const AbStoreCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.onFavourite,
    this.isFavourite = false,
  });
  final StoreListing listing;
  final VoidCallback onTap;
  final VoidCallback? onFavourite;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    final s = listing.store;
    final closed = s.status == StoreStatus.closed;

    final statusText = switch (s.status) {
      StoreStatus.open => l.storeOpen,
      StoreStatus.busy => l.storeBusyLonger,
      StoreStatus.closed => s.opensAtLabel != null ? l.storeOpensAt(s.opensAtLabel!) : l.storeClosed,
    };
    final eta = l.etaRange(listing.etaMin, listing.etaMax);
    final fee = s.freeDelivery || listing.deliveryFee.isZero
        ? l.freeDelivery
        : l.deliveryFee(listing.deliveryFee.format());

    return Semantics(
      button: true,
      label: l.storeCardSemantics(s.name, statusText, eta, fee),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AbLayout.gutter, vertical: AbSpace.s),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AbFoodImage(asset: s.imageAsset, width: 88, height: 88, icon: Icons.storefront_rounded, dimmed: closed),
              const SizedBox(width: AbSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(s.name, style: t.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (onFavourite != null)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: onFavourite,
                            icon: Icon(
                              isFavourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFavourite ? c.danger : c.textMuted,
                              size: AbIconSize.md,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: AbSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (s.isNew)
                          AbTag(l.storeNew, tone: AbTagTone.accent)
                        else
                          _Meta(icon: Icons.star_rounded, iconColor: c.ratingStar, text: s.rating.toStringAsFixed(1)),
                        _Meta(icon: Icons.schedule_rounded, text: eta),
                        _Meta(icon: Icons.place_outlined, text: l.distanceKm(_km(listing.distanceKm))),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.delivery_dining_rounded,
                          size: AbIconSize.sm,
                          color: s.freeDelivery ? c.success : c.textMuted,
                        ),
                        const SizedBox(width: AbSpace.xxs),
                        Flexible(
                          child: Text(
                            fee,
                            style: t.caption.copyWith(color: s.freeDelivery ? c.success : c.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (s.freeDelivery && !listing.deliveryFee.isZero) ...[
                          const SizedBox(width: AbSpace.xxs),
                          Text(
                            listing.deliveryFee.format(),
                            style: t.caption.copyWith(color: c.priceOld, decoration: TextDecoration.lineThrough),
                          ),
                        ],
                      ],
                    ),
                    if (s.cuisines.isNotEmpty)
                      Text(
                        s.cuisines.join(' · '),
                        style: t.caption.copyWith(color: c.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (s.status != StoreStatus.open || s.promoLabels.isNotEmpty) ...[
                      const SizedBox(height: AbSpace.xxs),
                      Wrap(
                        spacing: AbSpace.xxs,
                        runSpacing: AbSpace.xxs,
                        children: [
                          if (s.status == StoreStatus.busy) AbTag(l.storeBusyLonger, tone: AbTagTone.warning),
                          if (closed) AbTag(statusText),
                          for (final p in s.promoLabels.take(2)) AbPromoTag(p),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.iconColor});
  final IconData icon;
  final String text;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AbIconSize.sm, color: iconColor ?? context.colors.textMuted),
      const SizedBox(width: 2),
      Flexible(
        child: Text(
          text,
          style: context.text.caption.copyWith(color: context.colors.textMuted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

/// Price with optional struck-out original price.
class AbPrice extends StatelessWidget {
  const AbPrice({super.key, required this.price, this.original, this.small = false});
  final Money price;
  final Money? original;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final style = (small ? t.priceSm : t.price).copyWith(color: original != null ? c.priceDiscount : c.price);
    return Wrap(
      spacing: AbSpace.xxs,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        Text(price.format(), style: style),
        if (original != null)
          Text(
            original!.format(),
            style: t.caption.copyWith(color: c.priceOld, decoration: TextDecoration.lineThrough),
          ),
      ],
    );
  }
}

/// Horizontal carousel card (components.md §3.4 DishCard).
/// Put it in a horizontal list of height [AbDishCard.carouselHeight].
class AbDishCard extends StatelessWidget {
  /// Height that fits image + two-line name + price + store name at the user's text size.
  static double carouselHeight(BuildContext context) {
    final s = MediaQuery.textScalerOf(context);
    final t = context.text;
    double line(TextStyle st) => s.scale(st.fontSize!) * st.height!;
    return 112 + AbSpace.xs + line(t.titleSm) * 2 + line(t.priceSm) + line(t.caption) + AbSpace.xs;
  }

  const AbDishCard({
    super.key,
    required this.item,
    required this.storeName,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    required this.onTap,
  });

  final MenuItem item;
  final String storeName;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    return SizedBox(
      width: 148,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AbRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AbFoodImage(asset: item.imageAsset, width: 148, height: 112, dimmed: !item.isAvailable),
                if (item.discountPercent != null)
                  Positioned(
                    left: AbSpace.xs,
                    top: AbSpace.xs,
                    child: AbBadge.discount(l.discountBadge(item.discountPercent!)),
                  ),
                if (item.isAvailable)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: AbAddControl(
                      quantity: quantity,
                      onAdd: onAdd,
                      onRemove: onRemove,
                      addLabel: l.addToCartLabel(item.name),
                      removeLabel: l.removeOneLabel(item.name),
                      quantityLabel: l.quantityLabel(quantity),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AbSpace.xs),
            Flexible(
              child: Text(item.name, style: t.titleSm, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            if (!item.isAvailable)
              AbTag(l.soldOut)
            else
              AbPrice(price: item.price, original: item.originalPrice, small: true),
            Flexible(
              child: Text(
                storeName,
                style: t.caption.copyWith(color: c.textMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menu row on the store page (components.md §3.4 MenuItemRow).
class AbMenuItemRow extends StatelessWidget {
  const AbMenuItemRow({
    super.key,
    required this.item,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
  });

  final MenuItem item;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    final control = item.isAvailable
        ? AbAddControl(
            quantity: quantity,
            onAdd: onAdd,
            onRemove: onRemove,
            addLabel: l.addToCartLabel(item.name),
            removeLabel: l.removeOneLabel(item.name),
            quantityLabel: l.quantityLabel(quantity),
          )
        : AbTag(l.soldOut);

    return InkWell(
      onTap: item.isAvailable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: quantity > 0 ? c.accentStrong : Colors.transparent, width: 3)),
        ),
        padding: const EdgeInsets.fromLTRB(AbLayout.gutter - 3, AbSpace.s, AbLayout.gutter, AbSpace.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Opacity(
                opacity: item.isAvailable ? 1 : AbOpacity.disabled + 0.2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: t.titleSm),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.description,
                        style: t.bodySm.copyWith(color: c.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: AbSpace.xxs),
                    Wrap(
                      spacing: AbSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AbPrice(price: item.price, original: item.originalPrice, small: true),
                        if (item.popular) AbTag(l.popular, tone: AbTagTone.accent),
                        if (item.hasOptions) Text(l.customisable, style: t.caption.copyWith(color: c.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AbSpace.s),
            if (item.imageAsset != null)
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  children: [
                    AbFoodImage(asset: item.imageAsset, width: 96, height: 96, dimmed: !item.isAvailable),
                    Positioned(right: -4, bottom: -4, child: control),
                  ],
                ),
              )
            else
              control,
          ],
        ),
      ),
    );
  }
}

/// Sticky basket bar on the store page.
class AbCartBar extends StatelessWidget {
  const AbCartBar({super.key, required this.itemCount, required this.total, required this.onTap, this.shortfall});
  final int itemCount;
  final Money total;
  final VoidCallback onTap;

  /// Amount still needed to reach the minimum order, if any.
  final Money? shortfall;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.all(AbSpace.s),
      child: Material(
        color: c.accent,
        borderRadius: BorderRadius.circular(AbRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AbRadius.lg),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AbLayout.cartBar - AbSpace.xs),
            padding: const EdgeInsets.symmetric(horizontal: AbSpace.m, vertical: AbSpace.xs),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AbSpace.xs, vertical: 2),
                  decoration: BoxDecoration(color: c.surfaceDark, borderRadius: BorderRadius.circular(AbRadius.pill)),
                  child: Text('$itemCount', style: t.label.copyWith(color: c.onDark)),
                ),
                const SizedBox(width: AbSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.viewBasket, style: t.label.copyWith(color: c.onAccent)),
                      if (shortfall != null && !shortfall!.isNegative && !shortfall!.isZero)
                        Text(l.addMoreForMinimum(shortfall!.format()), style: t.caption.copyWith(color: c.onAccent)),
                    ],
                  ),
                ),
                Text(total.format(), style: t.price.copyWith(color: c.onAccent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AbPriceBreakdown extends StatelessWidget {
  const AbPriceBreakdown({super.key, required this.pricing});
  final Pricing pricing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    Widget row(String label, String value, {Color? color, TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AbSpace.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: style ?? t.body.copyWith(color: c.textMuted)),
          ),
          Text(
            value,
            style: (style ?? t.body).copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
    return Column(
      children: [
        row(l.priceSubtotal, pricing.subtotal.format()),
        row(
          l.priceDelivery,
          pricing.deliveryFee.isZero ? l.freeDelivery : pricing.deliveryFee.format(),
          color: pricing.deliveryFee.isZero ? c.success : null,
        ),
        row(l.priceService, pricing.serviceFee.format()),
        if (!pricing.discount.isZero) row(l.priceDiscount, '−${pricing.discount.format()}', color: c.success),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AbSpace.xs),
          child: Divider(),
        ),
        row(l.priceTotal, pricing.total.format(), style: t.titleMd),
      ],
    );
  }
}

class AbKpiTile extends StatelessWidget {
  const AbKpiTile({
    super.key,
    required this.label,
    required this.value,
    this.deltaPercent,
    this.large = false,
    this.onTap,
  });
  final String label;
  final String value;
  final double? deltaPercent;
  final bool large;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final l = AbL10n.of(context);
    final up = (deltaPercent ?? 0) >= 0;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(AbRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AbRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AbSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: large ? t.kpi : t.titleLg),
              ),
              Text(label, style: t.caption.copyWith(color: c.textMuted)),
              if (deltaPercent != null) ...[
                const SizedBox(height: AbSpace.xxs),
                Wrap(
                  spacing: AbSpace.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                      size: AbIconSize.sm,
                      color: up ? c.success : c.danger,
                    ),
                    Text(
                      '${deltaPercent!.abs().toStringAsFixed(1)}%',
                      style: t.labelSm.copyWith(color: up ? c.success : c.danger),
                    ),
                    Text(l.vsPrevious, style: t.caption.copyWith(color: c.textMuted)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
