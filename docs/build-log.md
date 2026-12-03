# Build log — Abshir

One line per screen or milestone item: ID · date · status · what is missing · what was harder than expected.
Plan: `docs/architecture.md` §6. Specs: `docs/design/`.

## M0 Foundations — 2026-11-13

### Done
| item | status | notes |
| --- | --- | --- |
| Monorepo | done | Dart **pub workspace** (root `pubspec.yaml`) instead of melos. Same layout, one fewer tool. `apps/{customer,partner,rider,admin}`, `packages/{core,data,ui,l10n}`, `packages/ui/example` (gallery). Flutter 3.47.7 / Dart 3.13.5 |
| Design tokens | done | `tools/gen_tokens.dart` generates `packages/ui/lib/src/tokens/ab_tokens.g.dart` from `docs/design/tokens.json`. CI fails if they drift. Contrast check runs in CI (`tools/contrast.py`, 43 pairs, 0 failures) |
| Theme | done | `AbTheme.light()` maps tokens to the Material 3 `ColorScheme`/`TextTheme`. `context.colors` / `context.text` extensions. Reduce-motion helper |
| Components | done | 30 primitives in `packages/ui`: AbButton (6 variants, loading, countdown), AbIconButton, AbAddControl, AbTextField, AbSearchBar, AbQuantityStepper, AbChip, AbTag, AbPromoTag, AbBadge, AbStatusDot, AbSkeleton, AbDelayedSkeleton, AbEmptyState, AbErrorState, AbOfflineBanner, AbTipBanner, showAbSnackbar, showAbSheet, AbFoodImage, AbSectionHeader, AbStoreCard, AbPrice, AbDishCard, AbMenuItemRow, AbCartBar, AbPriceBreakdown, AbKpiTile, AbOrderStepper, AbPinCodeDisplay, AbPartnerOrderCard, AbWordmark, AbComingSoonPage |
| Gallery | done | `packages/ui/example`: every component and state, with a text-size switch (1.0 / 1.3 / 2.0). Tests render it at all three sizes and check tap-target labels |
| Domain (`core`) | done | Money (integer minor units, KES/ETB), GeoPoint + ETA estimate, Zone, Store, StoreListing, Menu, ModifierGroup (validation), Cart (merge, replace-store guard), Order + OrderStatus/DeliveryStatus **transition tables**, Result/Failure with stable codes, repository contracts. 12 tests |
| Data (`data`) | done (fake) | Moyale seed data (8 invented demo restaurants, 2 zones), FakeCatalogRepository, FakeOrderEngine (quote rules, idempotent placeOrder, accept/reject/ready, offers, rider stages, PIN check, customer demo auto-progress). Riverpod providers that the Firebase layer will override. 5 tests incl. the full order path |
| l10n | done (en) | `packages/l10n` ARB → `AbL10n`. No hard-coded UI copy in components or screens |
| Routing | done | Every screen in the inventory has a route: customer 42 (S01–S44 minus S40 share sheet and S42 offline banner, which are not routes), partner 25, rider 23, admin 15. Unbuilt screens show `AbComingSoonPage` with their screen ID |
| CI | done | `.github/workflows/ci.yml`: tokens drift, contrast, l10n drift, format, analyze (fatal infos), all tests |

### Screens with real behaviour (first slices)
| ID | date | status | missing | harder than expected |
| --- | --- | --- | --- | --- |
| S10 Home | 2026-11-13 | partial | banners, category row, offers carousel, popular brands, address switcher, pull-to-refresh only re-reads fake data | Riverpod 3 retries failed providers silently for ~40 s while reporting "loading". Home now shows the error after the first failure and keeps retrying in the background |
| R03 Orders board | 2026-11-13 | partial | refund tab, alarm sound, order detail (R04), reject, extend prep, store switcher | — |
| D07 Rider home | 2026-11-13 | partial | map, offer sheet, background GPS | — |
| A02–A15 Admin shell | 2026-11-13 | stub | everything except navigation | — |

### Bugs found by the tests and fixed
- Partner order card header overflowed on a 390 px phone with two tags → tags now wrap to their own line.
- Empty state overflowed in short containers → it scrolls.
- At 2× text: store-card meta line, KPI delta row, cancelled-order row, chips, wordmark and dish carousel all clipped → flexible text, wrapping rows, scale-down wordmark, and `AbDishCard.carouselHeight(context)` which grows with text size.

### Deviations from the plan (decided, not forgotten)
- **melos → pub workspaces** (native in Dart 3.6+). Same structure.
- **No code generation yet** (no `riverpod_generator` / `freezed`). Providers and entities are hand-written and small. Revisit when Firestore DTOs arrive in M1.
- **Icons:** Flutter's built-in Material Icons (rounded variants, Apache 2.0) instead of the separate Material Symbols package. Same family, smaller dependency.
- **Fonts:** Poppins and Noto Sans Ethiopic load through `google_fonts` at runtime in development. **Before release they must be bundled as assets and runtime fetching turned off** (spec: no runtime font fetching).

### Open items blocked on you
1. **Firebase projects** (`abshir-dev`, `abshir-staging`, `abshir-prod`): create them in the Firebase console, then run `flutterfire configure` per app. Crashlytics, Remote Config, App Check and Auth wiring wait on this.
2. **Region decision** (architecture §1): measure latency from Moyale and check Ethiopian data-protection rules **before** creating the Firestore database. The location cannot be changed later.
3. **SMS OTP test** to a +251 and a +254 number once the dev project exists.
4. **Translations:** Kiswahili, Amharic, Afaan Oromo and Somali need professional translators. Only English ships today; nothing was machine-translated.
5. **Photography and logo:** `AbFoodImage` shows placeholders and `AbWordmark` is a text mark until real assets exist.

### Next: M1 vertical slice
Firebase wiring + the real order loop: S04–S09, S16–S19 (COD), S23, S24 · R01, R04 · D09–D12 · Functions `checkout.quote`, `checkout.placeOrder`, `orders.accept/reject/markReady`, dispatch + offers, delivery stages, accept/offer timeouts.
