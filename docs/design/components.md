# Abshir design system — components

Source of truth: `tokens.json` (contrast report: `contrast-report.txt`, 43 pairs, 0 AA failures).
Target: `packages/ui` (Flutter). This is a spec, not code. The skill's web outputs (`tokens.css`, Tailwind config) don't apply to a Flutter stack; §1 replaces them.


---

## 1. Token → Flutter mapping

| tokens.json | Flutter home | notes |
| --- | --- | --- |
| `color.*` | `AbColors extends ThemeExtension<AbColors>`, one field per role (kebab → camel: `text-muted` → `textMuted`) | read via `context.ab.colors.textMuted`. Widgets never use raw hex |
| | `ColorScheme` (for Material widgets): `primary`=accent, `onPrimary`=on-accent, `primaryContainer`=accent-container, `secondary`=secondary, `onSecondary`=on-secondary, `surface`=surface, `onSurface`=text, `onSurfaceVariant`=text-muted, `outline`=border-input, `outlineVariant`=border, `error`=danger, `onError`=on-danger, `surfaceContainerLowest`=surface, `surfaceContainerLow`=bg, `surfaceContainer`=surface-sunken, `inverseSurface`=surface-dark | `scaffoldBackgroundColor` = bg (#F7F7F7) |
| `type.*` | `AbTypography extends ThemeExtension` with `TextStyle`s (`display` … `kpi`). `TextTheme` mapped: displaySmall=display, headlineSmall=headline, titleLarge=title-lg, titleMedium=title-md, titleSmall=title-sm, bodyMedium=body, bodySmall=body-sm, labelLarge=label, labelMedium=label-sm, labelSmall=micro | `fontFamily: 'Poppins'`, `fontFamilyFallback: ['NotoSansEthiopic', 'NotoSans']`. Prices and countdowns add `FontFeature.tabularFigures()` |
| `space` | `abstract final class AbSpace { xxs=4, xs=8, s=12, m=16, l=20, xl=24, xxl=32, xxxl=40, huge=48 }` + `Gap` widgets | 4-pt grid only |
| `radius` | `AbRadius { xs 6, sm 8, md 12, lg 16, xl 24, pill 999 }` | |
| `shadow` | `AbShadows.raised / .overlay` (`List<BoxShadow>`) | cards are flat by default |
| `motion` | `AbMotion { fast 120ms, base 200ms, sheet 300ms, ease, emphasis }` | `AbMotion.of(context)` returns `Duration.zero` when `MediaQuery.disableAnimations` |
| `layout` | `AbLayout { gutter 16, appBar 56, bottomNav 64, cartBar 64, minTouch 48, maxContent 600 }` | breakpoints: compact <600, medium 600–839, expanded ≥840 (Material 3 window classes) |
| `icon` | Material Symbols Rounded via the `material_symbols_icons` package; `AbIcon(size: md)` | 24 default, 20 in dense rows, 16 inline with captions |

Theme rules:
- **Light theme only in v1.** A dark theme for the rider app's night mode is planned for M7. Role names are already compatible.
- **Text scaling:** layouts must hold at `textScaler` 1.3. Above that, single-line labels may wrap but must not clip. Test 1.0 / 1.3 / 2.0 in golden tests.
- **RTL:** none of the five launch languages is RTL. Still build with `EdgeInsetsDirectional` and `AlignmentDirectional` so Arabic can be added for the Somali/Borana community later.
- **Touch targets:** at least 48 × 48 dp everywhere (`AbLayout.minTouch`), including the small ➕ add button (visual 32, hit area 48).
- **Focus:** keyboard/D-pad and TalkBack focus show a 2 dp `focus` (deep green) ring with a 2 dp offset. Never remove focus indication.
- **Brand mark:** the Abshir logo is not designed yet. Until then, a text wordmark "Abshir" in Poppins 700, deep green, with the slogan "Good Food • A Brighter Day" in caption/text-muted.

### Colour usage rules (from the contrast check)
1. **Orange fills always carry deep-green content.** White on #FF7A00 is 2.6:1 and fails. Primary buttons, the cart bar, the ➕ add button and count badges use `on-accent` (#0E3B2E).
2. **Orange as text uses `accent-text` (#B35200)**: links, discounted prices, "Add KES 150 more".
3. **Thin orange indicators use `accent-strong` (#D96400)**: switch track on, radio/checkbox fill, selected tab underline, progress bars, the step-indicator line.
4. **Pressed orange gets lighter (`accent-pressed` #FF9433)**, not darker, so the label keeps contrast.
5. **Deep green is the second brand surface:** splash, the onboarding hero, the rider "online" header, campaign ribbons. On it: white text, `secondary` (#FFC247) highlights, orange only for large text and icons.
6. **Yellow (`secondary`)** is for ratings, promo ribbons, the "busy" status and celebratory moments. Text on it is always deep green.
7. **Status colours always come with an icon or word.** Colour is never the only signal: Open ● + "Open", Violated ⚠ + "Needs fix".

---

## 2. Foundations

```
Typography
  display      28/36 600  onboarding headlines, success screens (S23, D04)
  headline     22/30 600  page titles (S16 store name in header, R14 store name)
  title-lg     18/26 600  section headers ("Offers near you"), sheet titles
  title-md     16/24 600  card titles (store name), dialog titles
  title-sm     14/20 600  list row titles, menu item names
  body         14/22 400  default
  body-sm      13/20 400  meta lines, descriptions (max 2 lines, ellipsis)
  label        14/20 600  buttons, tabs, chips
  label-sm     12/16 500  small chips, tags
  caption      12/16 400  ETA, distance, timestamps
  micro        11/14 500  badges (never below 11)
  price        16/22 600  tabular; price-sm 14/20 600 in rows
  order-code   24/32 700  partner order number (R03), rider offer fee (D07)
  kpi          24/32 600  dashboard numbers (R14, R16, D15)

Spacing   4 8 12 16 20 24 32 40 48 — gutter 16, card padding 12–16, section gap 24, list row gap 12
Radius    chip/pill 999 · button 12 · card 16 · image 12 · sheet top 24 · badge 6 · input 12
Elevation flat cards on bg (#F7F7F7 vs #FFFFFF does the separation)
          raised (y2 b8 8%): sticky cart bar, bottom nav, map overlay buttons
          overlay (y8 b24 14%): sheets, dialogs, snackbars
Motion    120 ms taps/toggles · 200 ms page/section · 300 ms sheets · easeOutBack bump on add-to-cart
```

---

## 3. Components

Every component the product needs, with all its states. Format: variants · sizes · states · tokens · a11y · used on.

### 3.1 Actions

```
AbButton
  variants  primary (accent fill, on-accent label)
            secondary (surface fill, 1.5 border-strong, text label)
            tonal (accent-container fill, on-accent-container label)
            dark (surface-dark fill, on-dark label: confirm actions on map/rider screens)
            text (no fill, accent-text label)
            danger (danger fill, on-danger label) · danger-text
  sizes     sm 36 · md 44 · lg 52 (default for page CTAs). Full-width or hug. Min width 88
  states    default · pressed (accent-pressed / 10% overlay) · focus-visible (2dp focus ring) ·
            disabled (38% opacity, no ripple) · loading (spinner replaces leading icon, label stays,
            taps ignored, width locked) · countdown (trailing mm:ss, R03 Accept / D07 Accept)
  tokens    radius md 12, label style, icon 20, padding h16
  a11y      Semantics(button: true, enabled, label). Loading announces "Placing order…" via
            SemanticsService.announce. Countdown button label includes "expires in 2 minutes"
            but does not re-announce each second
  used on   everywhere. lg primary: S04, S06, S09, S18, S19, R03, D07, D12

AbSlideToConfirm
  variants  dark (default), accent
  states    idle · dragging (thumb follows, track fills accent-strong) · confirmed (check, haptic) · loading · disabled
  tokens    height 56, radius pill, thumb 48 surface with arrow icon
  a11y      Also exposes a double-tap action "Confirm picked up" for TalkBack (sliding is impossible with a
            screen reader). Semantics(onTap) fallback
  used on   D10 Picked up, D12 Delivered (prevents pocket taps)

AbIconButton
  variants  plain (transparent) · filled-circle (➕ add: accent fill, on-accent icon) · floating
            (surface + raised shadow: map recentre) · dark-circle (back button over photos: 40% scrim)
  sizes     visual 32 / 40, hit area always 48
  states    default · pressed · disabled · busy (spinner) · added (➕ becomes qty pill: "− 2 +")
  a11y      tooltip + semantic label required ("Add Chicken tibs to cart", "Recentre map")
  used on   S10, S11, S16 (add), S16/S17 (back over cover), S24/D07 (recentre), R03 (header icons)

AbFab (rider only)
  variants  online-toggle pill ("● Online ▾" / "Offline"), SOS (danger)
  used on   D07
```

### 3.2 Inputs

```
AbTextField
  variants  text · phone (zone prefix locked, "+254 ▾" / "+251 ▾" shown, 9-digit mask) ·
            multiline (notes, directions, max length counter) · numeric (price, qty) · password (admin)
  sizes     height 52, radius md
  states    empty (placeholder text-subtle) · focused (2dp focus border) · filled · error (danger border +
            message below with ⚠ icon) · disabled (surface-sunken fill) · read-only · loading suffix
  tokens    fill surface, border border-input 1dp, label title-sm above field (not floating, clearer in 5 languages)
  a11y      label always visible and linked; error text announced as live region; autofill hints
            (telephoneNumber, name, oneTimeCode)
  used on   S04, S06, S09, S12, S18 note, S29, R10, D03, A-series

AbOtpField
  6 boxes 48×56, auto-advance, paste whole code, SMS auto-fill (Android SMS Retriever / user consent)
  states    empty · typing · error (shake 120 ms + danger borders + message) · verifying (spinner) · success
  resend    text button with countdown "Send again in 0:45"
  a11y      a single semantic text field "6-digit code", not 6 separate fields
  used on   S05, R01, D02

AbSearchBar
  variants  static (looks like a field, navigates to S12; rotating hint every 3 s: "Search pizza, tibs, juice…")
            live (autofocus, clear ✕, voice input [could])
  tokens    height 48, radius pill, fill surface (on bg) or surface-sunken (on surface), leading search icon
  states    idle · typing · loading (thin accent-strong progress under the bar) · has-text (clear button)
  a11y      the rotating hint is not announced repeatedly; label "Search restaurants and dishes"
  used on   S10, S11, S12, S13, R09

AbQuantityStepper
  sizes     sm (row: 28 buttons) · lg (sheet: 40 buttons); hit area 48
  states    min reached (− becomes 🗑 at qty 1 in cart, disabled in sheet) · max reached (+ disabled, tooltip)
  a11y      Semantics(value: "2", increasedValue/decreasedValue) as an adjustable slider
  used on   S17, S18

AbSwitch / AbToggleRow
  track on accent-strong, thumb surface, track off border-strong; row = title + subtitle + switch
  states    on · off · pending (switch disabled + small spinner while a Firestore write confirms) · error (reverts + snackbar)
  used on   R09 item availability, S37 notification prefs, R05 auto-accept

AbRadioTile / AbCheckTile
  selected fill accent-container, 1.5 accent-strong border; radio dot accent-strong
  used on   S17 modifiers, S20 payment, S14 sort, R06 reject reasons, D13 issues

AbDropdownChip (opens a sheet, never a native menu: menus clip in long translations)
  used on   S11/S13 "Sort by ▾", "Cuisines ▾", R03 store switcher, R09 "Menu category ▾"
```

### 3.3 Navigation & structure

```
AbAppBar
  variants  default (surface, title-md left-aligned, back) · transparent-over-image (S16: icons on dark
            40% scrim circles, collapses to default on scroll) · brand (surface-dark, on-dark: campaign S11,
            rider D07) · large (headline title: R16 "Performance", S31)
  height    56; status bar icons dark on light bars, light on brand bar
  used on   all

AbLocationHeader (customer home)
  "Deliver to" caption + address label title-sm + ▾ ; trailing notification bell with dot
  states    loading (skeleton) · set · no-address ("Set your location", accent-text) · outside-zone (warning chip)
  used on   S10

AbBottomNav
  customer  Home · Search · Orders · Account (4)
  partner   Orders · Menu · Store · Insights · More (5) — Orders tab shows a count badge
  states    selected (icon filled + label text, 3dp accent-strong top indicator) · unselected (outline icon, text-muted)
  height    64 + safe area; raised shadow
  a11y      tabs are a TabBar semantics group, "Orders, tab 2 of 4, 1 active order"
  used on   customer & partner shells

AbTabBar (in-page)
  variants  scrollable underline (S16 menu categories, scroll-spy) · count tabs (R03: "New 3", "Preparing 4")
            · segmented pill (R14 periods, S34 voucher states)
  indicator 3dp accent-strong underline; selected label text 600, unselected text-muted 500
  used on   S13, S16, S25, S34, R03, R07, R09, R16

SectionHeader
  variants  plain (title-lg + optional "See all ›" text button) · ribbon (campaign: secondary fill,
            on-secondary text, radius pill, centred) · with-subtitle
  used on   S10, S11, R14, R17

AbBottomSheet
  drag handle, radius xl top, overlay shadow, max height 90%, scrim 48% deep green
  variants  modal (S14, S17, S20, S21, R15) · persistent/draggable (D07 offer sheet, S24 tracking)
  a11y      focus moves to the sheet title; Back closes it; announced as dialog
AbDialog
  variants  confirm · destructive (S38, replace-cart, reject order) · info
  rule      the destructive action is the right-hand button in danger-text, never the default
```

### 3.4 Content cards

```
StoreCard
  variants  list-row (thumb 88 left, text right) · with-dish-strip (row + 3 DishMini below) · compact (search, favourites)
  content   name (title-md, 1 line) · meta line (★ 4.5 · 25–35 min · 1.2 km) in caption text-muted ·
            delivery fee line (🛵 KES 50, or "Free delivery" in success + struck old fee) · cuisine line ·
            up to 2 PromoTags · favourite ♥
  states    open · busy ("Busy · longer wait" secondary-container tag) · closed (thumb 50% grey, "Opens 18:00"
            tag, stays tappable for viewing) · new ("New" accent tag, no rating yet → "New on Abshir" instead of ★)
            · loading (Skeleton)
  a11y      one merged semantic node: "Al-Amin Restaurant, rating 4.5, 25 to 35 minutes, delivery 50 shillings, open"
  used on   S10, S11, S13, S15, S35

DishCard (horizontal carousel)
  size      width 148, image 148×112 radius md
  content   image · DiscountBadge top-left · name (title-sm, 2 lines) · price (price-sm, price-discount if
            discounted) + old price struck (caption, price-old) · ➕ AbIconButton bottom-right · store name caption
  states    default · in-cart (➕ → qty pill) · sold-out (image greyed, "Sold out" tag, ➕ hidden)
  used on   S10, S11

MenuItemRow
  layout    text left (name title-sm, description body-sm 2 lines text-muted, price), image 96 right with ➕ overlapping corner;
            no-photo variant: ➕ at right edge, no placeholder box (saves space on 3G)
  states    default · in-cart (left accent-strong 3dp bar + qty) · sold-out · has-options ("Customisable" caption)
  used on   S16, S13 (dish results), R13 preview

StoreHeader (S16)
  cover image 16:9 with scrim → logo 56 radius md overlapping → name headline → meta row → InfoChips
  (delivery / pickup toggle if both, min order, hours ›) → PromoTags → StatusBanner when busy/closed
  used on   S16, R13

ModifierGroup
  header    name title-sm + "Required" (accent-container tag) or "Optional · choose up to 3" caption
  body      AbRadioTile (max 1) or AbCheckTile (multi) with price delta "+KES 50"
  states    unsatisfied-required after Add tap: danger-container header + message, auto-scroll + announce
  used on   S17, R11 editor preview

CartBar (sticky, S16)
  accent fill, on-accent content: qty bubble (surface-dark/on-dark) · "View basket" · total price
  states    hidden (empty cart) · filled · below-minimum (still tappable, subtitle "Add KES 150 more for delivery")
            · bump animation on add (easeOutBack, scale 1.04)
  used on   S16, S13

PriceBreakdown
  rows      label body text-muted / value body text (tabular), discount rows in success with "−",
            divider, total title-md 600. Info ⓘ on service fee opens an explanation sheet
  used on   S18, S19, S26, R04 (partner view shows commission & earnings instead)

PaymentMethodTile
  leading logo slot (provider-supplied marks used under each provider's brand rules), name, subtitle
  ("Pay with M-Pesa on your phone", "Pay the rider in cash"), radio
  states    selected · unavailable (disabled + reason "Not available for this restaurant")
  used on   S19, S20

VoucherCard
  ticket shape (notched edges), left stub in accent-container with value ("20% off"), right: title, min
  spend, expiry caption, Apply / "Applied ✓"
  states    available · applied · unavailable (greyed + reason) · expired · used
  used on   S21, S34

OrderStatusStepper
  vertical (S24): 5 steps — Order placed · Restaurant preparing · Ready for pickup · On the way · Delivered;
  done = accent-strong dot + line, current = pulsing ring (static when reduce-motion), upcoming = border-strong
  horizontal compact (S25 active order card)
  states    normal · delayed (current step caption in on-warning-container: "Taking longer than usual") ·
            cancelled (danger, reason line) · pickup mode (step 4 becomes "Ready to collect")
  a11y      "Step 2 of 5, restaurant preparing, estimated arrival 1:40 PM"
  used on   S24, S25, S26

LiveMap
  variants  tracking (store pin map-store, home pin map-customer, rider dot map-rider with heading, route
            map-route) · navigation (rider: route + take/drop pins) · picker (fixed centre pin, S08)
  states    loading tiles (bg + skeleton) · location stale > 60 s (chip "Updated 2 min ago") · no permission ·
            offline (cached tiles, banner)
  tokens    custom muted map style JSON (reduced POI noise, deep-green water/labels tint)
  a11y      the map is decorative for screen readers; all info also given in text (ETA, distance, address)
  used on   S08, S24, D07, D09, D11, A02

DriverCard
  avatar 48, name title-sm, vehicle + plate caption, ★ rating, call button (secondary circle)
  states    searching ("Finding a rider near you…" with animated dots) · assigned · reassigned (info snackbar)
  used on   S24

PinCodeDisplay (delivery PIN)
  four digits in order-code style on secondary-container, caption "Give this code to your rider only when you
  have your food"; tap → large view
  used on   S24 (from picked_up), S26

OrderCard (partner)
  header    order code (order-code style) + tags (Large order, Delivery by Abshir / Own delivery / Pickup)
  body      "3 items · KES 1,450", prep line with timer icon ("Ready in 14 min"), address line (own delivery only)
  footer    Accept button with countdown (New) / "Mark ready" (Preparing) / rider status (Ready: "Rider 2 min away")
  states    new-ringing (2dp accent-strong border pulse until acknowledged) · overdue (danger-container header) ·
            preparing · ready · refund (timeline variant)
  a11y      new orders announced: "New order AB-1042, 3 items, accept within 3 minutes"
  used on   R03, R07, R25

OfferSheet (rider)
  numbered offer chips when several are pending · fee kpi + bonus line in success
  ("+KES 50 if delivered by 12:30") · pickup block (store icon, name, area) · drop block (pin icon, area,
  landmark) · distances · Reject (secondary) + Accept (primary, timer fill sweeping left→right)
  states    ringing (sound + vibration loop) · expiring (last 5 s: timer in danger) · taken-by-other ("Offer no longer available")
  used on   D07

KpiTile
  variants  large (kpi + label + delta) · small (two per row) · with-chevron (drills down)
  delta     ▲ success / ▼ danger with %, compared to "previous period" caption
  states    loading skeleton · no-data ("—" + "No orders yet today")
  used on   R14, R16, D15

ChartPanel
  bar (orders) + line (earnings), axis labels caption, legend chips, tap a bar → tooltip
  colours   bars accent (decorative fill with labelled values), line surface-dark
  a11y      chart summary text above it ("Earnings up 15.9% vs last week") + "View as table"
  used on   R16

TimelineEntry
  dot (state colour) + text body + timestamp caption; vertical connector
  used on   R07, S29 claim status, A03

IssueList
  rows: icon + label + chevron, divider; final row: secondary button "Talk to support"
  used on   D13, S29, S28

RatingStars
  input (5 × 40 hit area, rating-star fill, tap or swipe) · display (16, with numeric value)
  a11y      input as adjustable: "Food rating, 4 of 5 stars"
  used on   S27, S16, StoreCard, R19
```

### 3.5 Small parts

```
AbChip
  variants  filter (toggle; selected accent-container fill + accent-strong border + check icon) ·
            dropdown (label + ▾) · choice (single select) · input (removable ✕) · category-photo (S10: 56 round
            photo + label caption below)
  height    36 (hit 48), radius pill, label-sm/label
  used on   S10, S11, S13, S14, R07, R16

AbBadge
  count (on-accent on accent, micro, min 18, "99+") · dot (8, danger for alerts) · discount ("−30%",
  secondary fill, on-secondary micro 600)
  used on   bottom nav, R03 tabs, DishCard, bell

AbTag (pill, micro/label-sm, radius xs)
  neutral (surface-sunken/text-muted) · accent (accent-container/on-accent-container) · success · warning ·
  danger · info. Fixed meanings:
    "Free delivery" success · "Busy" warning · "Closed" neutral · "New" accent · "Large order" warning ·
    "Delivery by Abshir" info · "Own delivery" neutral · "Pickup" accent · "Needs fix" danger (was "Violated") ·
    "Popular" accent (was "Recommended")
  used on   StoreCard, OrderCard, R09

PromoTag
  secondary-container fill, on-secondary-container label-sm, leading % icon: "20% off over KES 1,000"
  used on   StoreCard, StoreHeader

StatusDot + label
  ● success "Open" · ● secondary "Busy" · ● text-subtle "Closed" · ● success "Online" · ● text-subtle "Offline"
  used on   R14, R15, R17, D07

TipBanner
  info-container fill, icon, body-sm, dismiss ✕ (remembered per user)
  used on   R09 photo tip, R07 refund guide, S19 cash tip ("Have exact change ready")

OfflineBanner
  surface-dark full-width strip under the app bar: "You're offline. Showing saved info." + Retry
  partner variant: danger fill, "No connection — you will miss new orders", persistent (must be loud)
  used on   all apps

Skeleton
  surface-sunken blocks with a 1.2 s shimmer (static when reduce-motion); shapes for card, row, text, kpi
  rule      show skeleton after 300 ms only (avoid flashing on fast loads)

EmptyState
  original illustration (commissioned, Moyale-flavoured; placeholder: Material symbol 64 in accent-container
  circle) · title-md · body text-muted · one primary or text action
  copy      fresh per screen, e.g. S25: "No orders yet" / "Your first meal is a tap away." [Find food]
  used on   every list

ErrorState
  inline (row with ⚠ + Retry) · full-page (illustration, "Something went wrong", Retry, Contact support)
  rule      messages come from the error code table (architecture §2), never raw exceptions

AbSnackbar
  info (surface-dark/on-dark) · success (✓ icon) · error (danger-container/on-danger-container) · with action
  above the cart bar / bottom nav; 4 s, 8 s with action; announced politely
```

---

## 4. Screen layout patterns

| pattern | structure | screens |
| --- | --- | --- |
| Feed | AbLocationHeader → AbSearchBar (static) → category row → banner carousel (16:7, radius lg, auto-advance 5 s, paused in low-data mode) → sections (carousel or list) → infinite StoreCard list | S10, S11, S15 |
| Store | collapsing StoreHeader → sticky AbTabBar (scroll-spy) → MenuItemRow sections → CartBar | S16 |
| Form page | AbAppBar → scroll body (gutter 16, fields gap 16) → bottom-pinned lg primary button in safe area | S04–S09, S19, R10, D03 |
| Map-first | full-bleed LiveMap → floating AbAppBar controls → draggable AbBottomSheet (peek 40%) | S24, D07, D09, D11 |
| Board | count AbTabBar → OrderCard list (gap 12) → pull to refresh; tablet: list pane 400 + detail pane | R03, R07 |
| Dashboard | header (store, status) → KpiTile grid (1 large + 2 small) → sections | R14, R16, D15 |
| Medium/expanded widths | content max 600 centred (customer); partner uses list-detail two-pane at ≥840; admin web uses NavigationRail + content | partner, admin |

## 5. Voice (UI copy)

Plain, warm, short. Second person. Numbers with the currency code ("KES 1,450", "ETB 320"). Times as "1:40 PM" (Amharic: local format setting). No exclamation marks in errors. Every string goes in the ARB files from the first commit. Examples: "Finding a rider near you…", "Your food is on the way", "Give this code to your rider", "The restaurant is busy, so expect a longer wait".

## 6. Done criteria for the primitives (built in M0)

1. `packages/ui/example` gallery app: one page per section above, every state toggled. Golden tests at textScaler 1.0 / 1.3 / 2.0 and in the Amharic locale.
2. `contrast.py tokens.json` passes in CI (exit 0).
3. TalkBack walkthrough of the gallery: every interactive node has a label, and slide-to-confirm has its tap alternative.
