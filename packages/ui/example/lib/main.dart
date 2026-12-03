import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';

/// Abshir design-system gallery: every primitive, every state, in isolation.
/// Done criteria: docs/design/components.md §6.
void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key, this.useBrandFonts = true});
  final bool useBrandFonts;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Abshir UI gallery',
    debugShowCheckedModeBanner: false,
    theme: AbTheme.light(useBrandFonts: widget.useBrandFonts),
    localizationsDelegates: AbL10n.localizationsDelegates,
    supportedLocales: AbL10n.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(_scale)),
      child: child!,
    ),
    home: GalleryPage(scale: _scale, onScale: (v) => setState(() => _scale = v)),
  );
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key, required this.scale, required this.onScale});
  final double scale;
  final ValueChanged<double> onScale;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int _qty = 0;
  int _stepper = 1;
  bool _chip = true;
  bool _switch = true;
  bool _loading = false;
  CustomerStep _step = CustomerStep.preparing;

  static Money kes(int v) => Money.major(v, Currency.kes);

  static final _item = MenuItem(
    id: 'i1',
    storeId: 's1',
    categoryId: 'c',
    name: 'Chicken pilau',
    description: 'Spiced rice with tender chicken, served with kachumbari.',
    price: kes(450),
    originalPrice: kes(520),
    popular: true,
    modifierGroups: const [ModifierGroup(id: 'g', name: 'Size', options: [])],
  );

  static Store _store(StoreStatus s, {bool free = false, int ratings = 128, String name = 'Sunrise Grill House'}) =>
      Store(
        id: 's1',
        zoneId: 'moyale-ke',
        name: name,
        cuisines: const ['Grill', 'Kenyan'],
        location: const GeoPoint(3.51, 39.05),
        addressText: '',
        status: s,
        prepMinutes: 20,
        minOrder: kes(300),
        deliveryRadiusKm: 5,
        rating: 4.6,
        ratingCount: ratings,
        opensAtLabel: '17:00',
        freeDelivery: free,
        promoLabels: const ['10% off over KES 1,500'],
      );

  static StoreListing _listing(Store s) =>
      StoreListing(store: s, distanceKm: 1.2, deliveryFee: kes(80), etaMin: 25, etaMax: 35);

  static Order _order() {
    final now = DateTime.now();
    return Order(
      id: 'o1',
      shortCode: 'KE-1042',
      customerId: 'c',
      customerName: 'Amina',
      storeId: 's1',
      storeName: 'Sunrise Grill House',
      mode: DeliveryMode.platform,
      lines: [OrderLine(itemId: 'i', name: 'Chicken pilau', quantity: 3, unitPrice: kes(450))],
      pricing: Pricing(subtotal: kes(1350), deliveryFee: kes(80), serviceFee: kes(68), discount: kes(100)),
      paymentMethod: PaymentMethod.cod,
      address: const DeliveryAddress(location: GeoPoint(3.51, 39.05), landmark: 'Blue gate opposite the mosque'),
      status: OrderStatus.placed,
      deliveryStatus: DeliveryStatus.none,
      placedAt: now,
      etaAt: now.add(const Duration(minutes: 35)),
      prepMinutes: 14,
      isLarge: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final order = _order();

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AbSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AbSpace.s),
            child: Text(title, style: t.headline),
          ),
          ...children,
        ],
      ),
    );
    Widget wrap(List<Widget> children) => Wrap(
      spacing: AbSpace.s,
      runSpacing: AbSpace.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    Widget card(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: AbSpace.s),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(AbRadius.lg)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );

    final swatches = <(String, Color, Color)>[
      ('accent', c.accent, c.onAccent),
      ('accent-strong', c.accentStrong, c.surface),
      ('accent-text', c.surface, c.accentText),
      ('accent-container', c.accentContainer, c.onAccentContainer),
      ('secondary', c.secondary, c.onSecondary),
      ('surface-dark', c.surfaceDark, c.onDark),
      ('bg', c.bg, c.text),
      ('surface', c.surface, c.text),
      ('text-muted', c.surface, c.textMuted),
      ('success', c.success, c.onSuccess),
      ('danger', c.danger, c.onDanger),
      ('info', c.infoContainer, c.onInfoContainer),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Abshir UI gallery'),
        actions: [
          PopupMenuButton<double>(
            tooltip: 'Text size',
            icon: const Icon(Icons.format_size_rounded),
            initialValue: widget.scale,
            onSelected: widget.onScale,
            itemBuilder: (_) => [
              for (final s in [1.0, 1.3, 2.0]) PopupMenuItem(value: s, child: Text('${s}x')),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AbLayout.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(AbLayout.gutter),
            children: [
              section('Brand', [
                Container(
                  padding: const EdgeInsets.all(AbSpace.xl),
                  decoration: BoxDecoration(color: c.surfaceDark, borderRadius: BorderRadius.circular(AbRadius.lg)),
                  child: const Center(
                    child: AbWordmark(name: 'Abshir', slogan: 'Good Food • A Brighter Day', onDark: true),
                  ),
                ),
              ]),
              section('Colour roles', [
                wrap([
                  for (final (name, bg, fg) in swatches)
                    Container(
                      width: 128,
                      height: 64,
                      padding: const EdgeInsets.all(AbSpace.xs),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(AbRadius.md),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(name, style: t.labelSm.copyWith(color: fg)),
                    ),
                ]),
              ]),
              section('Type scale', [
                for (final e in AbTypeScale.all.keys)
                  Text(
                    e,
                    style: AbTypeScale.all[e]!.copyWith(fontFamily: t.body.fontFamily, color: c.text),
                  ),
                const SizedBox(height: AbSpace.xs),
                Text('ሰላም — Amharic uses the Noto Sans Ethiopic fallback', style: t.body),
              ]),
              section('Buttons', [
                wrap([
                  AbButton(label: 'Place order', onPressed: () {}),
                  AbButton(label: 'Placing…', loading: true, onPressed: () {}),
                  AbButton(label: 'Disabled', onPressed: null),
                  AbButton(label: 'Change', variant: AbButtonVariant.secondary, onPressed: () {}),
                  AbButton(label: 'Apply voucher', variant: AbButtonVariant.tonal, onPressed: () {}),
                  AbButton(label: 'Picked up', variant: AbButtonVariant.dark, onPressed: () {}),
                  AbButton(label: 'See all', variant: AbButtonVariant.text, onPressed: () {}),
                  AbButton(label: 'Delete account', variant: AbButtonVariant.danger, onPressed: () {}),
                  AbButton(label: 'Accept', trailing: '02:45', size: AbButtonSize.md, onPressed: () {}),
                  AbButton(
                    label: _loading ? 'Loading' : 'Toggle loading',
                    loading: _loading,
                    size: AbButtonSize.sm,
                    onPressed: () => setState(() => _loading = !_loading),
                  ),
                ]),
                const SizedBox(height: AbSpace.s),
                wrap([
                  AbIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Back', onPressed: () {}),
                  AbIconButton(
                    icon: Icons.my_location_rounded,
                    tooltip: 'Recentre map',
                    onPressed: () {},
                    variant: AbIconButtonVariant.floating,
                  ),
                  AbIconButton(
                    icon: Icons.favorite_border_rounded,
                    tooltip: 'Save',
                    onPressed: () {},
                    variant: AbIconButtonVariant.scrim,
                  ),
                  AbAddControl(
                    quantity: _qty,
                    onAdd: () => setState(() => _qty++),
                    onRemove: () => setState(() => _qty--),
                    addLabel: 'Add',
                    removeLabel: 'Remove',
                    quantityLabel: 'Quantity $_qty',
                  ),
                ]),
              ]),
              section('Inputs', [
                AbSearchBar(
                  hint: 'Search dishes or restaurants',
                  semanticLabel: 'Search',
                  readOnly: true,
                  onTap: () {},
                ),
                const SizedBox(height: AbSpace.m),
                const AbTextField(
                  label: 'Phone number',
                  prefixText: '+254 ',
                  hint: '712 345 678',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AbSpace.m),
                const AbTextField(
                  label: 'Landmark',
                  hint: 'e.g. Blue gate opposite the mosque',
                  errorText: 'Add a landmark so your rider can find you',
                ),
                const SizedBox(height: AbSpace.m),
                const AbTextField(label: 'Disabled', hint: 'Read only', enabled: false),
                const SizedBox(height: AbSpace.m),
                wrap([
                  AbQuantityStepper(value: _stepper, label: 'Quantity', onChanged: (v) => setState(() => _stepper = v)),
                  AbQuantityStepper(
                    value: _stepper,
                    large: true,
                    label: 'Quantity',
                    onChanged: (v) => setState(() => _stepper = v),
                  ),
                  Switch(value: _switch, onChanged: (v) => setState(() => _switch = v)),
                  Checkbox(value: _switch, onChanged: (v) => setState(() => _switch = v ?? false)),
                ]),
              ]),
              section('Chips, tags, badges', [
                wrap([
                  AbChip(label: 'Free delivery', selected: _chip, onTap: () => setState(() => _chip = !_chip)),
                  AbChip(label: 'Sort by', kind: AbChipKind.dropdown, onTap: () {}),
                  AbChip(label: 'Cuisines', kind: AbChipKind.dropdown, onTap: () {}),
                ]),
                const SizedBox(height: AbSpace.s),
                wrap(const [
                  AbTag('Free delivery', tone: AbTagTone.success),
                  AbTag('Busy', tone: AbTagTone.warning),
                  AbTag('Closed'),
                  AbTag('New on Abshir', tone: AbTagTone.accent),
                  AbTag('Delivery by Abshir', tone: AbTagTone.info),
                  AbTag('Needs fix', tone: AbTagTone.danger),
                  AbPromoTag('10% off over KES 1,500'),
                  AbBadge.count(3),
                  AbBadge.count(120),
                  AbBadge.discount('−13%'),
                  AbBadge.dot(),
                  AbStatusDot(status: AbStatus.open, label: 'Open'),
                  AbStatusDot(status: AbStatus.busy, label: 'Busy'),
                  AbStatusDot(status: AbStatus.closed, label: 'Closed'),
                ]),
              ]),
              section('Store cards', [
                card(AbStoreCard(listing: _listing(_store(StoreStatus.open)), onTap: () {}, onFavourite: () {})),
                card(AbStoreCard(listing: _listing(_store(StoreStatus.busy, free: true)), onTap: () {})),
                card(AbStoreCard(listing: _listing(_store(StoreStatus.closed)), onTap: () {})),
                card(
                  AbStoreCard(
                    listing: _listing(
                      _store(
                        StoreStatus.open,
                        ratings: 0,
                        name: 'A restaurant with a very long name that keeps going past the edge',
                      ),
                    ),
                    onTap: () {},
                  ),
                ),
                card(
                  const Padding(
                    padding: EdgeInsets.all(AbSpace.m),
                    child: Row(
                      children: [
                        AbSkeleton.box(width: 88, height: 88),
                        SizedBox(width: AbSpace.s),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AbSkeleton(width: 160, height: 16),
                              SizedBox(height: AbSpace.xs),
                              AbSkeleton(width: 120),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
              section('Dishes & menu rows', [
                SizedBox(
                  height: AbDishCard.carouselHeight(context),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      AbDishCard(
                        item: _item,
                        storeName: 'Sunrise Grill House',
                        quantity: _qty,
                        onAdd: () => setState(() => _qty++),
                        onRemove: () => setState(() => _qty--),
                        onTap: () {},
                      ),
                      const SizedBox(width: AbSpace.s),
                      AbDishCard(
                        item: MenuItem(
                          id: 'x',
                          storeId: 's',
                          categoryId: 'c',
                          name: 'Fish fry',
                          price: kes(650),
                          isAvailable: false,
                        ),
                        storeName: 'Sunrise Grill House',
                        quantity: 0,
                        onAdd: () {},
                        onRemove: () {},
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                card(
                  AbMenuItemRow(
                    item: _item,
                    quantity: _qty,
                    onTap: () {},
                    onAdd: () => setState(() => _qty++),
                    onRemove: () => setState(() => _qty--),
                  ),
                ),
                card(
                  AbMenuItemRow(
                    item: MenuItem(
                      id: 'y',
                      storeId: 's',
                      categoryId: 'c',
                      name: 'Kitfo (special)',
                      price: kes(520),
                      isAvailable: false,
                    ),
                    quantity: 0,
                    onTap: () {},
                    onAdd: () {},
                    onRemove: () {},
                  ),
                ),
                AbCartBar(itemCount: 2, total: kes(900), onTap: () {}),
                AbCartBar(itemCount: 1, total: kes(150), shortfall: kes(150), onTap: () {}),
              ]),
              section('Checkout', [
                card(
                  Padding(
                    padding: const EdgeInsets.all(AbSpace.m),
                    child: AbPriceBreakdown(pricing: order.pricing),
                  ),
                ),
              ]),
              section('Tracking', [
                wrap([
                  for (final s in CustomerStep.values)
                    AbChip(label: s.name, selected: _step == s, onTap: () => setState(() => _step = s)),
                ]),
                card(
                  Padding(
                    padding: const EdgeInsets.all(AbSpace.m),
                    child: AbOrderStepper(step: _step, delayedNote: 'Taking a little longer than usual'),
                  ),
                ),
                card(
                  const Padding(
                    padding: EdgeInsets.all(AbSpace.m),
                    child: AbOrderStepper(step: CustomerStep.placed, cancelled: true),
                  ),
                ),
                const AbPinCodeDisplay(pin: '4821'),
              ]),
              section('Restaurant & rider', [
                AbPartnerOrderCard(
                  order: order,
                  ringing: true,
                  acceptRemaining: const Duration(minutes: 2, seconds: 45),
                  onAccept: () {},
                ),
                const SizedBox(height: AbSpace.s),
                AbPartnerOrderCard(
                  order: order.copyWith(status: OrderStatus.preparing),
                  onReady: () {},
                ),
                const SizedBox(height: AbSpace.s),
                Row(
                  children: const [
                    Expanded(
                      child: AbKpiTile(
                        label: 'Estimated earnings',
                        value: 'KES 25,400',
                        deltaPercent: 15.9,
                        large: true,
                      ),
                    ),
                    SizedBox(width: AbSpace.s),
                    Expanded(
                      child: AbKpiTile(label: 'Cancelled', value: '2', deltaPercent: -33.3),
                    ),
                  ],
                ),
              ]),
              section('Feedback', [
                const AbTipBanner(message: 'Dishes with photos get more orders.', onDismiss: _noop),
                const SizedBox(height: AbSpace.s),
                const AbOfflineBanner(
                  message: "You're offline. Showing saved info.",
                  onRetry: _noop,
                  retryLabel: 'Retry',
                ),
                const SizedBox(height: AbSpace.s),
                const AbOfflineBanner(message: 'No connection. You could miss new orders.', loud: true),
                const SizedBox(height: AbSpace.s),
                AbErrorState(
                  title: '',
                  body: "Can't reach Abshir. Check your connection.",
                  retryLabel: 'Try again',
                  onRetry: () {},
                  inline: true,
                ),
                card(
                  const SizedBox(
                    height: 300,
                    child: AbEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No orders yet',
                      body: 'Your first meal is a tap away.',
                      actionLabel: 'Find food',
                      onAction: _noop,
                    ),
                  ),
                ),
                wrap([
                  AbButton(
                    label: 'Show snackbar',
                    variant: AbButtonVariant.secondary,
                    size: AbButtonSize.md,
                    onPressed: () => showAbSnackbar(context, 'Added to your basket', tone: AbSnackTone.success),
                  ),
                  AbButton(
                    label: 'Show sheet',
                    variant: AbButtonVariant.secondary,
                    size: AbButtonSize.md,
                    onPressed: () => showAbSheet<void>(
                      context,
                      title: 'Sort by',
                      builder: (_) => ListView(
                        shrinkWrap: true,
                        children: const [
                          ListTile(title: Text('Recommended')),
                          ListTile(title: Text('Nearest')),
                          ListTile(title: Text('Fastest')),
                        ],
                      ),
                    ),
                  ),
                ]),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

void _noop() {}
