import 'package:abshir_core/abshir_core.dart';
import 'package:abshir_data/abshir_data.dart';
import 'package:abshir_l10n/abshir_l10n.dart';
import 'package:abshir_ui/abshir_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where the customer is ordering to. M0: a fixed demo address in Moyale, Kenya.
/// M1 replaces this with the saved-address flow (S07–S09, S32).
final deliveryAddressProvider = Provider<DeliveryAddress>(
  (ref) => const DeliveryAddress(location: Seed.keCenter, landmark: 'Near the main market', label: 'home'),
);

final currentZoneIdProvider = Provider<String>((ref) => 'moyale-ke');

final nearbyStoresProvider = StreamProvider<List<StoreListing>>((ref) {
  final repo = ref.watch(catalogRepositoryProvider);
  final address = ref.watch(deliveryAddressProvider);
  return repo.watchNearby(zoneId: ref.watch(currentZoneIdProvider), from: address.location);
});

/// S10 Home — first slice: location header, search entry, nearby restaurants
/// with loading, empty and error states. Banners, categories and offers come in M2.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AbL10n.of(context);
    final c = context.colors;
    final address = ref.watch(deliveryAddressProvider);
    final stores = ref.watch(nearbyStoresProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(nearbyStoresProvider.future),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AbLayout.gutter, AbSpace.s, AbSpace.xs, AbSpace.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: '${l.deliverTo} ${address.landmark}',
                          excludeSemantics: true,
                          child: InkWell(
                            onTap: () => context.push('/account/addresses'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.deliverTo, style: context.text.caption.copyWith(color: c.textMuted)),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        address.landmark,
                                        style: context.text.titleSm,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(Icons.expand_more_rounded, color: c.text, size: AbIconSize.md),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      AbIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l.notificationsTitle,
                        onPressed: () => context.go('/home/notifications'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AbLayout.gutter),
                  child: AbSearchBar(
                    hint: l.searchHint,
                    semanticLabel: l.searchLabel,
                    readOnly: true,
                    onTap: () => context.go('/search'),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AbSpace.xl)),
              SliverToBoxAdapter(child: AbSectionHeader(title: l.homeNearbyTitle)),
              // Show the error as soon as the first attempt fails. Riverpod keeps
              // retrying in the background and swaps in data if a retry succeeds.
              ...(stores.hasError && !stores.hasValue
                      ? AsyncValue<List<StoreListing>>.error(stores.error!, stores.stackTrace!)
                      : stores)
                  .when(
                    loading: () => [SliverList.builder(itemCount: 4, itemBuilder: (_, _) => const _StoreSkeleton())],
                    error: (e, _) => [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: AbErrorState(
                          title: l.errorGenericTitle,
                          body: l.errorNetwork,
                          retryLabel: l.actionRetry,
                          onRetry: () => ref.invalidate(nearbyStoresProvider),
                        ),
                      ),
                    ],
                    data: (list) => list.isEmpty
                        ? [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: AbEmptyState(
                                icon: Icons.storefront_outlined,
                                title: l.homeEmptyTitle,
                                body: l.homeEmptyBody,
                              ),
                            ),
                          ]
                        : [
                            SliverList.separated(
                              itemCount: list.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(indent: AbLayout.gutter, endIndent: AbLayout.gutter),
                              itemBuilder: (context, i) => AbStoreCard(
                                listing: list[i],
                                onTap: () => context.push('/store/${list[i].store.id}'),
                              ),
                            ),
                          ],
                  ),
              const SliverToBoxAdapter(child: SizedBox(height: AbSpace.xl)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreSkeleton extends StatelessWidget {
  const _StoreSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: AbLayout.gutter, vertical: AbSpace.s),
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
              AbSkeleton(width: 200),
              SizedBox(height: AbSpace.xs),
              AbSkeleton(width: 120),
            ],
          ),
        ),
      ],
    ),
  );
}
