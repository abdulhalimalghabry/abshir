# Architecture: Abshir food-delivery platform

Input: `docs/features.csv` (screen IDs S/R/D/A, flows F01–F33).
Companion files: `docs/firebase/` holds draft Security Rules, composite indexes and Storage/RTDB rules. They are copied into the project at build time.
Date: 2026-11-12 · Status: plan, no app code.

The user's stack is fixed: **Flutter + Clean Architecture + Riverpod + GoRouter + Firebase**. Firebase replaces the skill's default Postgres stack, so the "schema" below is a Firestore document model enforced by Security Rules and Cloud Functions instead of SQL.

---

## 1. Stack

| layer | choice | why |
| --- | --- | --- |
| apps | Flutter 3.x stable, Dart 3, **4 apps in one melos monorepo** (customer, partner, rider, admin-web) | one language and one design system; separate apps keep each install small and each permission set minimal |
| state | Riverpod 2 with code generation (`@riverpod`) | compile-safe providers, `AsyncValue` gives loading/error/data for every screen state in the spec |
| routing | GoRouter, `StatefulShellRoute.indexedStack` for tabs | deep links, redirects for auth/zone/approval guards, keeps tab state |
| models | `freezed` + `json_serializable` | immutable entities, sealed unions for order status and failures |
| local storage | `isar` (or `hive_ce`) for cart, recent searches, outbox queue; `shared_preferences` for flags | the cart must survive app kills on low-end phones; the rider needs an offline outbox |
| database | **Cloud Firestore** (Native mode) | realtime listeners for orders and boards, offline cache built in, no server to run |
| live GPS | **Firebase Realtime Database** (`riderLocations`) | writes every 5–10 s per rider are cheaper and faster in RTDB than in Firestore (billed by bandwidth, not per write) |
| server logic | **Cloud Functions for Firebase, 2nd gen, TypeScript** | every money movement and status change runs here inside transactions; one codebase, `functions/src/<domain>` |
| delayed jobs | **Cloud Tasks** (via `onTaskDispatched`) + **Cloud Scheduler** (`onSchedule`) | exact per-order timeouts (accept, offer, payment, refund deadline) and nightly jobs |
| auth | Firebase Authentication: phone OTP (customer, partner, rider); email + password + TOTP MFA (admin) | phone is the identity everyone in Moyale has; roles in **custom claims** |
| push | Firebase Cloud Messaging (data + notification messages) | order status, restaurant new-order alarm, rider offers |
| SMS fallback | **Africa's Talking** SMS + Voice API (official, KE and ET coverage) | restaurant offline alerts, OTP backup later. Firebase SMS covers OTP in v1 |
| payments KE | **Safaricom M-Pesa Daraja**: STK Push (C2B), B2C (refunds, rider payouts), Transaction Status | the default way people pay in Kenya; official public API |
| payments ET | **Chapa** (aggregator: telebirr, CBE Birr, M-PESA ET, cards) | one documented API instead of three separate telco integrations; swap for direct Telebirr later if fees justify it |
| payments both | **Cash on delivery** | launch requirement; tracked by the rider cash ledger |
| maps | `google_maps_flutter` (display), `geolocator` (GPS), `geoflutterfire_plus` for geohash queries; navigation opens the Google Maps app via intent | no paid Directions/Places calls in v1. ETA = distance × road factor ÷ vehicle speed + prep time |
| files | Cloud Storage for Firebase (menu photos, rider documents, refund evidence) + **Resize Images extension** | client compresses to ≤1600 px; the extension makes 200/600 px thumbnails for 3G |
| search | v1: `searchTokens` array on stores and items (prefix tokens, lower-cased, per language); v2: Typesense or Algolia Firebase extension | Firestore has no full-text search; the town is small enough for token search at launch |
| config | Remote Config (fees display, timeouts, min app version, flags) | change behaviour without a store release |
| quality | Crashlytics, Analytics, Performance Monitoring, **App Check** (Play Integrity / reCAPTCHA Enterprise on web) | crash triage on the device spread in the market; blocks scripted abuse of callables |
| admin web | Flutter Web on **Firebase Hosting** | reuses `abshir_ui` and the repositories; staff-only |
| CI/CD | GitHub Actions: `melos analyze/test`, Functions tests on the Emulator Suite, Firebase App Distribution for beta APKs | emulators make the rules and Functions testable without a real project |
| environments | 3 Firebase projects: `abshir-dev`, `abshir-staging`, `abshir-prod`; Flutter flavors + `flutterfire configure` per flavor | test money flows in sandbox (Daraja sandbox, Chapa test keys) without touching prod |
| region | Firestore, Functions, Tasks, Storage: **`europe-west1`**; RTDB: `europe-west1` | RTDB only exists in us-central1 / europe-west1 / asia-southeast1. Keeping everything colocated beats `africa-south1` on feature support. **Measure latency from Moyale in week 1 before locking the region; Firestore location cannot be changed later.** |

**Not used:** no separate backend server, no SQL, no microservices. Every privileged operation is a Cloud Function.

---

## 2. Flutter structure (Clean Architecture)

```
abshir/
├─ melos.yaml
├─ apps/
│  ├─ customer/   lib/{main_dev,main_prod}.dart, app/router.dart, features/...
│  ├─ partner/
│  ├─ rider/
│  └─ admin/      (web)
├─ packages/
│  ├─ core/       entities, value objects (Money, GeoPoint, OrderId), enums, Failure, Result<T>
│  ├─ data/       Firestore/RTDB/Functions data sources, DTOs (freezed), mappers, repository impls
│  ├─ ui/         tokens, ThemeData, AbButton… (see docs/design/components.md)
│  ├─ l10n/       ARB: en, sw, am, om, so
│  └─ testing/    fakes, fixtures, golden helpers
└─ functions/     TypeScript, src/{orders,dispatch,payments,refunds,payouts,stats,users,admin,shared}
```

Per feature (example: `apps/customer/lib/features/checkout/`):

```
domain/
  entities/quote.dart               (freezed)
  repositories/checkout_repository.dart   (abstract)
  usecases/get_quote.dart, place_order.dart
data/
  checkout_repository_impl.dart     (calls FunctionsDataSource → maps DTO → entity, errors → Failure)
presentation/
  checkout_controller.dart          (@riverpod AsyncNotifier<CheckoutState>)
  checkout_page.dart, widgets/
```

Rules:
- `domain` imports only `core`. No Flutter, no Firebase.
- Repositories return `Future<Result<T>>` or `Stream<T>`. Failures are a sealed class: `NetworkFailure`, `PermissionFailure`, `ValidationFailure(code)`, `PaymentFailure(code)`, `NotFound`, `Unknown`.
- Callable errors use `HttpsError` with a stable `details.code` (e.g. `STORE_CLOSED`, `OUT_OF_RADIUS`, `BELOW_MINIMUM`, `VOUCHER_INVALID`). The app maps the code to a localized message.
- Providers: `xRepositoryProvider` (data), `xUseCaseProvider`, `xControllerProvider` (UI). Live documents use `StreamProvider.family` (e.g. `orderStreamProvider(orderId)`).
- Router guards read `authStateProvider`, `sessionProvider` (zone, profile complete, roles) through `refreshListenable`.

---

## 3. Data model (Firestore schema)

Conventions applied to every collection, mirroring the skill's SQL rules:

| SQL rule | Firestore equivalent here |
| --- | --- |
| uuid primary key | auto document IDs. Readable `shortCode` only where humans read it (orders) |
| `created_at`, `updated_at` | `createdAt`, `updatedAt` as server `Timestamp` (UTC). Display converted to EAT (UTC+3) |
| owner column | `customerId` / `storeId` / `riderId` / `zoneId` on every owned doc, used by rules and queries |
| foreign keys + `on delete` | references are IDs. Deletes are **soft** (`deletedAt`, `isActive`) for anything referenced by orders. Order docs **snapshot** names, prices and addresses so history survives edits |
| indexes | single-field automatic. Composite ones in `firebase/firestore.indexes.json` |
| enums / checks | string enums validated in Security Rules (client-writable docs) and in zod schemas in Functions |
| money | integer **minor units** (`amountMinor`: KES cents, ETB santim) + `currency` (`KES`/`ETB`). Never floats |
| access rules | **Security Rules + server-only writes** for all state and money fields. Clients write only profile, addresses, favourites, menu content (store staff), ticket messages, reviews via callable |

**40 collections** (top-level and subcollections). Writer key: **C** customer client · **S** store-staff client · **R** rider client · **F** Functions only · **A** admin via Functions.

### 3.1 Zones and users

```
zones/{zoneId}                                   writer: A      ("moyale-ke", "moyale-et")
  name: map<lang,string>, country: "KE"|"ET", currency: "KES"|"ETB", phonePrefix: "+254"|"+251",
  polygon: array<GeoPoint>, center: GeoPoint, isActive: bool,
  paymentMethods: array<"cod"|"mpesa"|"chapa"|"wallet">,
  fees: { deliveryBaseMinor, deliveryPerKmMinor, deliveryMaxKm, serviceFeePct, serviceFeeMinMinor,
          serviceFeeMaxMinor, smallOrderThresholdMinor, smallOrderFeeMinor },
  dispatch: { radiusKm, offerTimeoutSec, maxOffers, acceptTimeoutSec, riderCashLimitMinor },
  supportPhone, whatsapp, legal: { termsUrl, privacyUrl }, createdAt, updatedAt

users/{uid}                                      writer: C (profile fields) / F (rest)
  name, phone (E.164), email?, zoneId, language: "en"|"sw"|"am"|"om"|"so",
  walletBalanceMinor: int (F only), currency, defaultAddressId?,
  fcmTokens: array<string> (C, max 5), notificationPrefs: { promo: bool, orders: true },
  stats: { orders, cancelled, refundClaims } (F), riskFlags: array (F),
  status: "active"|"blocked"|"deleted", createdAt, updatedAt, deletedAt?
users/{uid}/addresses/{id}                       writer: C
  label: "home"|"work"|"other", customLabel?, geo: GeoPoint, geohash, zoneId,
  landmark (required), directions, building?, floor?, phone, createdAt, updatedAt
users/{uid}/favourites/{storeId}                 writer: C   { createdAt }
users/{uid}/walletTx/{id}                        writer: F
  type: "refund"|"payment"|"adjustment"|"promo_credit", amountMinor (+/-), currency,
  orderId?, refundRequestId?, balanceAfterMinor, note, createdAt
users/{uid}/notifications/{id}                   writer: F (C may set read=true)
  title, body, deeplink, kind: "order"|"promo"|"system", read: bool, createdAt
users/{uid}/vouchers/{voucherId}                 writer: F
  status: "available"|"used"|"expired", usedOnOrderId?, usedCount, grantedAt, expiresAt
```

Custom claims (set by Functions only): `{ role: { customer: true, rider?: true, admin?: "super"|"ops"|"support"|"finance" }, storeIds?: [..], zoneId }`. Claims are capped at 1000 bytes, which is fine for a few stores per user.

### 3.2 Stores and menus

```
stores/{storeId}                                 writer: S (content fields) / A (commercial fields) / F (rating, status timers)
  zoneId, name: map<lang,string>, description: map, cuisines: array<string>, searchTokens: array<string> (F),
  photos: { cover, logo }, geo, geohash, addressText, landmark, phone,
  status: "open"|"busy"|"closed", busyExtraMins, closedUntil?: Timestamp,
  openingHours: map<"mon".."sun", array<{from:"08:00", to:"22:00"}>>, holidays: array<date string>,
  prepTimeMins, acceptMode: "manual"|"auto",
  deliveryModes: array<"platform"|"merchant"|"pickup">, deliveryRadiusKm, minOrderMinor,
  merchantDeliveryFeeMinor?, priceLevel?,
  rating: { avg, count } (F), commissionPct (A), payout: { method: "mpesa"|"chapa"|"bank", account } (A),
  approval: "approved"|"suspended" (A), flags: { large_order_notice_mins }, createdAt, updatedAt
stores/{storeId}/members/{uid}                   writer: A / owner via F
  role: "owner"|"manager"|"staff", name, phone, createdAt
stores/{storeId}/categories/{id}                 writer: S
  name: map, sort: int, schedule?: { days, from, to }, isActive, createdAt, updatedAt
stores/{storeId}/items/{id}                      writer: S (except flags.violated → A)
  categoryId, name: map, description: map, priceMinor, currency, photo?, thumb?,
  modifierGroupIds: array, isAvailable: bool, availabilitySchedule?, sort,
  flags: { violated: bool (A), violationReason?, recommended: bool },
  searchTokens (F trigger), createdAt, updatedAt, deletedAt?
stores/{storeId}/modifierGroups/{id}             writer: S
  name: map, required: bool, min: int, max: int,
  options: array<{ id, name: map, priceMinor, isAvailable }>, createdAt, updatedAt
stores/{storeId}/dailyStats/{yyyy-mm-dd}         writer: F
  ordersValid, ordersCancelled, salesMinor, deliveryFeeMinor, otherRevenueMinor, commissionMinor,
  promoExpenseMinor, otherExpenseMinor, estEarningsMinor, avgPrepMins, rejectCount, ratingsAvg
merchantApplications/{id}                        writer: anyone signed-in (create) / A
  applicantId (uid), businessName, licenceNo, ownerName, phone, zoneId, geo, addressText, cuisines, photos,
  payout, status: "submitted"|"needs_info"|"approved"|"rejected", reviewNote, createdAt, updatedAt
```

### 3.3 Orders

Two status fields, so neither side's state machine blocks the other:

```
status (order lifecycle)       pending_payment → placed → preparing → ready → completed
                                         ↘ cancelled (from pending_payment | placed | preparing | ready)
delivery.status (courier leg)  none → searching → assigned → at_store → picked_up → at_customer → delivered
                                (pickup mode: none throughout; merchant mode: store drives out_for_delivery/delivered)
```

Customer stepper (S24) is derived: Placed (placed) → Accepted (preparing) → Ready (ready) → On the way (picked_up / at_customer) → Delivered (delivered / completed).

```
orders/{orderId}                                 writer: F only
  shortCode: "KE-1042" (per-zone daily counter), zoneId, currency,
  customerId, customerSnapshot: { name, phone },
  storeId, storeSnapshot: { name, phone, geo, addressText },
  riderId?, riderSnapshot?: { name, phone, vehicleType, photo },
  mode: "platform"|"merchant"|"pickup",
  items: array<{ itemId, name, qty, unitPriceMinor, modifiers: array<{groupId, optionId, name, priceMinor}>,
                 note?, lineTotalMinor }>,
  pricing: { subtotalMinor, deliveryFeeMinor, serviceFeeMinor, smallOrderFeeMinor, discountMinor,
             walletUsedMinor, totalMinor, dueOnDeliveryMinor },
  voucherId?, quoteId,
  payment: { method: "cod"|"mpesa"|"chapa"|"wallet", status: "pending"|"paid"|"failed"|"cod_due"|"cod_collected"|
             "refunded"|"partially_refunded", attemptId?, paidAt? },
  address: { geo, landmark, directions, building, floor, phone } (snapshot), distanceKm,
  customerNote?, cutlery: bool,
  status, delivery: { status, offeredTo?: uid, offerCount, assignedAt?, pickedUpAt?, deliveredAt? },
  pinHash (sha256 of 4-digit PIN + salt), pinAttempts,
  prepMins, readyEtaAt, etaAt,
  cancel?: { by: "customer"|"store"|"rider"|"system"|"admin", reason, at },
  flags: { large: bool, late: bool, escalated: bool },
  timestamps: { placedAt, acceptedAt, readyAt, completedAt },
  idempotencyKey, createdAt, updatedAt
orders/{orderId}/events/{id}                     writer: F
  type: "placed"|"accepted"|"prep_extended"|"ready"|"rider_assigned"|"rider_at_store"|"picked_up"|
        "rider_at_customer"|"delivered"|"cancelled"|"refund_*"|"note", actor: { role, uid }, payload: map, at
orders/{orderId}/private/secrets                 writer: F, readable by customer only   { pin: "4821" }
quotes/{quoteId}                                 writer: F (TTL 15 min, field `expiresAt`)
  customerId, storeId, payload (normalised cart + pricing), signatureHash, expiresAt
paymentAttempts/{id}                             writer: F
  orderId, provider: "mpesa"|"chapa", kind: "charge"|"refund"|"payout", amountMinor, currency,
  providerRef (CheckoutRequestID / tx_ref), status: "initiated"|"succeeded"|"failed"|"timeout",
  rawResult (redacted), createdAt, updatedAt
idempotency/{key}                                writer: F (TTL 24 h)   { result: { orderId }, createdAt, expiresAt }
counters/{zoneId_yyyymmdd}                       writer: F   { next: int }
```

### 3.4 Riders and dispatch

```
riders/{uid}                                     writer: R (profile subset) / F / A
  zoneId, name, phone, photo, vehicleType: "motorbike"|"bicycle"|"foot"|"car", plate?,
  approval: "draft"|"submitted"|"needs_docs"|"approved"|"rejected"|"suspended", rejectionReason?, suspendedUntil?,
  trainingPassed: bool (F), online: bool (F via setOnline), activeOrderIds: array (F), capacity: int (default 1),
  geohash (F, refreshed every 60 s from RTDB for dispatch queries), lastSeenAt,
  stats: { completed, completionRate, onTimeRate, acceptRate, rating } (F),
  cashOnHandMinor (F), payout: { method, account }, balanceMinor (F), freeWithdrawalsLeftThisWeek (F),
  createdAt, updatedAt
riders/{uid}/documents/{type}                    writer: R (until approved) / A
  type: "licence"|"vehicle_registration"|"national_id"|"selfie"|"work_permit", storagePath, expiresAt?, status
riders/{uid}/dailyEarnings/{yyyy-mm-dd}          writer: F
  deliveries, deliveryFeeMinor, onTimeRewardMinor, campaignRewardMinor, tipsMinor, totalMinor, final: bool
riders/{uid}/cashLedger/{id}                     writer: F
  type: "collected"|"deposited"|"adjustment", amountMinor, orderId?, reference, createdAt
riders/{uid}/trainingResults/{courseId}          writer: F   { score, passed, attempts, passedAt }
offers/{offerId}                                 writer: F (rider responds via callable)
  orderId, riderId, zoneId, feeMinor, bonusMinor, bonusDeadlineAt?, distanceToStoreKm, distanceToCustomerKm,
  storeSnapshot, dropSnapshot (landmark + area only, no phone), status: "sent"|"accepted"|"rejected"|"expired"|"withdrawn",
  expiresAt, createdAt, respondedAt?
reminders/{id}                                   writer: F/A   riderId, kind, orderId?, text, appealable: bool, createdAt
appeals/{id}                                     writer: R (create once per reminder) / A
  riderId, reminderId, text, evidencePaths, status: "open"|"accepted"|"rejected", decisionNote, createdAt, updatedAt
trainingCourses/{id}                             writer: A   title: map, mustLearn: bool, content, quiz: array, passScore
RTDB  /riderLocations/{uid}                      writer: that rider only
  { lat, lng, heading, speed, accuracy, ts }   — readable by: admins; customer of an order assigned to this rider (via
                                                 /orderWatchers/{uid}/{customerUid}: true, written by F)
```

### 3.5 Support, refunds, reviews, promos, money

```
refundRequests/{id}                              writer: F (via callables)
  orderId, customerId, storeId, zoneId, reason: "missing_items"|"wrong_items"|"quality"|"not_delivered"|"late"|"other",
  items: array<{ itemId, name, qty, amountMinor }>, photos: array<storagePath>, requestedMinor,
  status: "pending"|"approved"|"rejected"|"auto_approved"|"escalated"|"resolved_approved"|"resolved_rejected",
  storeDecision?: { decision, reason, at, by }, opsDecision?: {...}, refundTo: "wallet"|"original",
  deadlineAt (createdAt + 48 h), timeline: array<{ text, at }>, createdAt, updatedAt
tickets/{id}                                     writer: F create / A update
  from: { role: "customer"|"store"|"rider", uid }, orderId?, zoneId, category (D13 / S29 lists),
  status: "open"|"waiting_user"|"resolved", assigneeId?, priority, lastMessageAt, createdAt
tickets/{id}/messages/{id}                       writer: ticket owner (C/S/R) or A
  authorRole, authorId, text, attachments, createdAt
reviews/{orderId}                                writer: F (via submitReview)   (one per order → doc ID = orderId)
  storeId, riderId?, customerId, foodRating 1–5, riderRating? 1–5, tags, text, photos,
  reply?: { text, at }, visible: bool, createdAt
vouchers/{id}                                    writer: A
  zoneId, code?, title: map, type: "percent"|"fixed"|"free_delivery", value, maxDiscountMinor, minSpendMinor,
  eligibility: { newUsersOnly, storeIds?, paymentMethods? }, perUserLimit, totalBudgetMinor, spentMinor (F),
  validFrom, validTo, fundedBy: "abshir"|"store", isActive, createdAt
campaigns/{id}                                   writer: A
  zoneId, title: map, banner, theme, sections: array<{ type: "stores"|"items", title: map, ids }>,
  termsDocId?, startsAt, endsAt, sort, isActive
contentDocs/{id}                                 writer: A    (FAQs, terms, academy lessons)   kind, lang, title, body
ledger/{id}                                      writer: F    (double-entry, append-only)
  txGroupId, account: "customer:{uid}"|"store:{id}"|"rider:{uid}"|"abshir:revenue"|"abshir:promo"|"cash:rider:{uid}"|
           "provider:mpesa"|"provider:chapa", debitMinor, creditMinor, currency, orderId?, kind, createdAt
payouts/{id}                                     writer: F / A approve
  party: "store"|"rider", partyId, amountMinor, currency, method, account, status: "requested"|"approved"|
  "sent"|"failed", paymentAttemptId?, periodFrom?, periodTo?, createdAt, updatedAt
auditLog/{id}                                    writer: F    actor, action, target, before, after, at
```

### 3.6 Hard constraints (enforced in transactions, not in the UI)

| constraint | where it's enforced |
| --- | --- |
| one rider per order | `respondOffer` transaction: order `delivery.status == "searching"` and `offeredTo == uid`, else `OFFER_GONE` |
| legal status transitions only | `transition(orderId, from[], to, actor)` helper: reads the order in a transaction, checks the transition table §3.3 and actor permission, writes order + event atomically |
| order placed once per tap | `idempotency/{key}` created in the same transaction as the order |
| voucher per-user limit and budget | `placeOrder` transaction reads `users/{uid}/vouchers/{vid}` and `vouchers/{vid}.spentMinor` |
| wallet never negative | wallet debits in a transaction that checks `walletBalanceMinor >= amount` |
| PIN brute force | `pinAttempts` ≤ 5, then the rider must contact support |
| rider cash limit | dispatch skips COD orders for riders with `cashOnHandMinor ≥ zone.dispatch.riderCashLimitMinor` |
| unique readable order code | `counters/{zone_day}` incremented in the `placeOrder` transaction |
| one review per order | review doc ID = orderId; `create` fails if it exists |
| one appeal per reminder | appeal doc ID = reminderId |
| no cross-border orders | `quoteCheckout`: `store.zoneId == address.zoneId == user.zoneId` |

---

## 4. API (callable Cloud Functions, webhooks, jobs)

All callables require Auth + App Check and validate input with zod. Errors use `HttpsError` + `details.code`. Writes that change state go through the shared `transition()` helper.

### F01 Registration & onboarding · F10 account
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `users.bootstrap` | create/refresh `users/{uid}`, set customer claim + zone | signed-in | `{ zoneId, language, name? }` | `{ profile }` | S05, S06 |
| `users.updateProfile` | name/email/language/prefs | self | partial profile | `{ ok }` | S06, S37 |
| `users.registerFcmToken` | add token (max 5, LRU) | self | `{ token, app }` | `{ ok }` | all apps |
| `users.requestDeletion` | block if active order, anonymise PII, revoke tokens, keep orders/ledger | self (recent sign-in) | `{ reason? }` | `{ ok }` | S38, D21 |
| `zones.resolve` | point-in-polygon → zone or null | anyone | `{ lat, lng }` | `{ zoneId? }` | S08, S41 |

(Addresses, favourites, ticket messages and rider appeals (doc ID = reminderId) are direct client writes validated by rules.)

### F02–F05 Discovery, search, menu, cart
Mostly **direct Firestore reads** (stores by `zoneId` + geohash range, categories, items, campaigns). No callables needed except:
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `search.query` (v2 only) | proxy to Typesense/Algolia with zone filter | anyone | `{ q, zoneId, type }` | hits | S13 |

### F06 Checkout & payment
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `checkout.quote` | re-price cart from DB, check store open/busy, radius, min order, modifiers, availability, voucher, wallet; save `quotes/{id}` | customer | `{ storeId, addressId, mode, items[], voucherId?, useWallet }` | `{ quoteId, pricing, etaMins, warnings[] }` or `STORE_CLOSED`, `OUT_OF_RADIUS`, `BELOW_MINIMUM`, `ITEM_UNAVAILABLE`, `VOUCHER_INVALID` | S18, S19, S21 |
| `checkout.placeOrder` | in one transaction: idempotency check, quote valid, counter, voucher/wallet debit, create order (`placed` for COD/wallet-only, `pending_payment` otherwise), ledger, PIN; then start payment | customer | `{ quoteId, paymentMethod, phoneForPayment?, idempotencyKey, note? }` | `{ orderId, next: "track"|"await_payment", checkoutUrl? }` | S19, S22, S23 |
| `payments.retry` | new STK Push / Chapa link for a `pending_payment` order | customer | `{ orderId, method }` | `{ ok, checkoutUrl? }` | S22 |
| `payments.switchToCod` | pending_payment → placed with COD (if zone allows) | customer | `{ orderId }` | `{ ok }` | S22 |

### F07 Tracking · F31 rider delivery · F21 store order handling
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `orders.cancelByCustomer` | allowed in `pending_payment`/`placed`; later → `CANCEL_NOT_ALLOWED` (support) | customer (owner) | `{ orderId, reason }` | `{ ok, refund }` | S24 |
| `orders.accept` | placed → preparing, set prepMins/readyEtaAt, cancel the accept-timeout task, schedule dispatch | store member | `{ orderId, prepMins }` | `{ ok }` | R03, R04 |
| `orders.reject` | placed → cancelled, mark items sold out, full refund | store member | `{ orderId, reason, soldOutItemIds[] }` | `{ ok }` | R06 |
| `orders.extendPrep` | +5/+10/+15 min, push to customer | store member | `{ orderId, minutes }` | `{ ok }` | R04 |
| `orders.markReady` | preparing → ready; notify rider/customer | store member | `{ orderId }` | `{ ok }` | R04 |
| `orders.merchantDelivery` | merchant mode: out_for_delivery / delivered (PIN) | store member | `{ orderId, step, pin? }` | `{ ok }` | R04 |
| `orders.pickupCollected` | pickup mode: verify PIN → completed | store member | `{ orderId, pin }` | `{ ok }` | R04 |
| `stores.setStatus` | open / busy(+mins) / closed(until) | store manager+ | `{ storeId, status, minutes?, until? }` | `{ ok }` | R15 |
| `stores.setAcceptMode` | manual/auto | store manager+ | `{ storeId, mode }` | `{ ok }` | R05 |
| `riders.setOnline` | checks approved + training + inside zone + cash limit; sets `online` | rider | `{ online, lat, lng }` | `{ ok }` or `OUTSIDE_ZONE`, `TRAINING_REQUIRED`, `CASH_LIMIT` | D07 |
| `dispatch.respondOffer` | accept → assign (transaction); reject → next candidate | rider | `{ offerId, accept, reason? }` | `{ ok, orderId? }` / `OFFER_GONE` | D07 |
| `delivery.arrivedStore` | assigned → at_store | assigned rider | `{ orderId, lat, lng }` | `{ ok }` | D09 |
| `delivery.pickedUp` | at_store → picked_up; requires order `ready` (or store confirm); checklist stored | assigned rider | `{ orderId, checkedItemIds[] }` | `{ ok }` | D10 |
| `delivery.arrivedCustomer` | picked_up → at_customer; starts 10-min no-contact timer | assigned rider | `{ orderId, lat, lng }` | `{ ok }` | D11 |
| `delivery.complete` | verify PIN (or support override), COD collected → cash ledger, delivered, order completed, earnings, ledger | assigned rider | `{ orderId, pin, cashCollectedMinor?, photoPath? }` | `{ ok }` / `PIN_WRONG` | D12 |
| `delivery.unassign` | before pickup only; hurts completion rate unless the issue is approved | assigned rider | `{ orderId, reason }` | `{ ok }` | D13 |

### F09 Problems & refunds · F22 store refunds
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `refunds.request` | within 48 h of completion; validate items/amount; small claim from a trusted customer → auto_approved; else pending + deadline task | customer | `{ orderId, reason, items[], photos[], refundTo }` | `{ refundRequestId, status }` | S29 |
| `refunds.storeDecide` | approve → refund; reject → **escalated** to ops (not final) | store member | `{ id, decision, reason? }` | `{ ok }` | R08 |
| `refunds.opsDecide` | final decision; wallet or provider refund; ledger; who pays (store/rider/Abshir) | admin ops | `{ id, decision, amountMinor, chargeTo }` | `{ ok }` | A10 |
| `tickets.create` | open a ticket for any role (D13 categories, S29 "other") | any signed-in | `{ category, orderId?, text, attachments[] }` | `{ ticketId }` | S30, D13, D14, R22 |
| `reviews.submit` | one per order, within 7 days; updates aggregates via trigger | customer (owner) | `{ orderId, foodRating, riderRating?, tags, text, photos }` | `{ ok }` | S27 |
| `reviews.reply` | store reply | store manager+ | `{ orderId, text }` | `{ ok }` | R19 |

### F20/F30 Onboarding · F23 menu · F32 money · F33 appeals
| function | does | who | input | output | screens |
| --- | --- | --- | --- | --- | --- |
| `merchants.apply` | create application | signed-in | form | `{ id }` | R02 |
| `riders.submitApplication` | draft → submitted after all documents uploaded | rider | `{ }` | `{ ok }` | D03 |
| `training.submitQuiz` | score server-side; set `trainingPassed` when all must-learn courses pass | rider | `{ courseId, answers }` | `{ score, passed }` | D06 |
| `riders.requestWithdrawal` | balance check, weekly free-withdrawal counter, create payout | rider | `{ amountMinor }` | `{ payoutId }` | D16 |
| `riders.recordCashDeposit` | ops confirms cash received from rider (or M-Pesa paybill reference) | admin ops | `{ riderId, amountMinor, reference }` | `{ ok }` | A08, D23 |
| `stats.exportReport` | CSV of orders/earnings for a period → Storage signed URL | store manager+ | `{ storeId, from, to }` | `{ url }` | R20 |

### Admin (A-series)
`admin.approveMerchant`, `admin.approveRider`, `admin.setStoreCommercials`, `admin.moderateItem`, `admin.reassignOrder`, `admin.cancelOrder`, `admin.manualAssign`, `admin.upsertVoucher`, `admin.upsertCampaign`, `admin.upsertZone`, `admin.approvePayout`, `admin.broadcast`, `admin.setClaims`. Each requires an admin claim with the right sub-role, and each writes `auditLog`.

### Webhooks in
| endpoint | from | does | idempotency |
| --- | --- | --- | --- |
| `POST /webhooks/mpesa/stk` | Daraja STK callback | match `CheckoutRequestID` → attempt → order `placed` or `failed` | ignore if attempt already final. **Verify by calling Transaction Status / STK Query**, never trust the body alone |
| `POST /webhooks/mpesa/b2c/result` & `/timeout` | Daraja B2C | payouts/refunds sent or failed | keyed by `ConversationID` |
| `POST /webhooks/chapa` | Chapa | charge result | verify the HMAC signature header **and** call Chapa's verify endpoint with `tx_ref` |
| `POST /webhooks/africastalking/voice` (later) | Africa's Talking | IVR "press 1 to accept order" for offline restaurants | keyed by session ID |

All webhooks are HTTPS functions with an unguessable path secret. Daraja callbacks also get an IP allow-list check (Safaricom publishes its ranges). They respond 200 fast and do the work in a Cloud Task.

### Webhooks/notifications out
FCM (all status events; high-priority **data** messages for the new-order alarm and rider offers), SMS via Africa's Talking (restaurant unseen order after 60 s, rider unreachable, OTP backup later).

### Jobs
| job | type | schedule / trigger | does |
| --- | --- | --- | --- |
| `tasks.paymentTimeout` | Cloud Task | placeOrder + 3 min | still `pending_payment` → STK Query; then cancel |
| `tasks.acceptTimeout` | Cloud Task | placed + `acceptTimeoutSec` (Remote Config, default 180 s) | still `placed` → cancel, full refund, count against store. Auto-accept stores are accepted immediately |
| `tasks.unseenOrderAlert` | Cloud Task | placed + 60 s | still `placed` → SMS (later: voice call) to the store phone |
| `tasks.dispatch` | Cloud Task | at accept, scheduled for `readyEtaAt − travel time to store` (min: now) | pick candidates (geohash ring, online, approved, under capacity and cash limit), rank by ETA to store, then idle time, then on-time rate; create offer |
| `tasks.offerExpiry` | Cloud Task | offer + `offerTimeoutSec` (default 30 s) | expired → next candidate; after `maxOffers` → widen radius → flag ops (A04) + push customer "finding a rider" |
| `tasks.noContactTimer` | Cloud Task | arrivedCustomer + 10 min | enable "contact support" outcome; notify ops |
| `tasks.refundDeadline` | Cloud Task | refund request + 48 h | store didn't answer → escalate to ops |
| `triggers.onOrderWrite` | Firestore trigger | orders/{id} update | fan-out FCM, notification docs, `orderWatchers` grants for RTDB, analytics events |
| `triggers.onReviewCreate` | Firestore trigger | reviews/{id} | update store/rider rating aggregates (transaction) |
| `triggers.onItemWrite` / `onStoreWrite` | Firestore trigger | items, stores | rebuild `searchTokens`, sync claims for members |
| `sched.syncRiderGeohash` | Scheduler | every 1 min | copy RTDB rider positions → `riders.geohash`; mark riders with no ping for 3 min offline |
| `sched.dailyStats` | Scheduler | 00:15 EAT daily | compute `stores/*/dailyStats`, `riders/*/dailyEarnings` final for yesterday |
| `sched.voucherExpiry` | Scheduler | 01:00 EAT daily | expire user vouchers and campaigns |
| `sched.payoutBatch` | Scheduler | Mon & Thu 10:00 EAT | create store settlements (commission deducted); reset rider free withdrawals Monday |
| `sched.cleanup` | Scheduler | hourly | delete expired quotes and idempotency docs (also Firestore TTL policies) |
| `sched.lateOrders` | Scheduler | every 2 min | flag orders past `etaAt` + 10 min → `flags.late`, ops dashboard, customer push |

**Route count:** 51 callables (38 app-facing + 13 admin) + 5 webhook endpoints + 17 jobs/triggers.

---

## 5. Parts that bite

- **Time zones:** both zones are EAT (UTC+3) with no daylight saving. Store everything as UTC `Timestamp`. Opening hours are stored as local "HH:mm" and evaluated in `Africa/Nairobi` / `Africa/Addis_Ababa` on the server. Amharic users may read times on the Ethiopian 12-hour clock (6 h offset), so format with an explicit locale option. Never compute "open now" from the device clock alone: the server decides in `quote`.
- **Clock skew on countdowns:** the R03 "Accept 14:55" and D07 offer timers are computed from server `expiresAt` minus a server-time offset fetched at app start. Cheap phones often have the wrong time.
- **Idempotency:** `placeOrder` uses a client-generated key. Webhooks arrive twice or out of order, so attempts are updated only from non-final to final. Cloud Tasks may retry, so every task re-reads state and exits if the step is already done.
- **Races:** two riders accepting one order, a store accepting just as the accept-timeout fires, a customer cancelling as the store accepts. All go through `transition()` in a Firestore transaction with an expected `from` status. The loser gets a clean error code.
- **Money:** integer minor units, a double-entry `ledger`, and wallet changes only inside transactions. COD orders create a receivable on the rider (`cash:rider:{uid}`), cleared by deposits. A nightly reconciliation report compares the ledger with M-Pesa/Chapa statements.
- **Payment truth:** never mark an order paid from the client or from a raw callback. Always confirm with the provider's query/verify endpoint.
- **Rate limits & quotas:** Daraja sandbox/prod rate limits and an OAuth token that expires hourly (cache the token in memory with expiry). Firestore holds about 1 sustained write/s per document, so never increment a hot counter per order on the store doc. Use the nightly `dailyStats`, and a sharded counter only if needed. FCM: one message per token, batched with `sendEach`.
- **Realtime cost:** riders write location to RTDB, not Firestore. Customers listen to one order doc + one RTDB node. The store board listens to one query. Detach listeners when screens close (`autoDispose`).
- **Offline:** Firestore offline persistence is on for reads. **Callables need a network**, so the rider app keeps an Isar **outbox** of stage actions with timestamps and replays them in order. The server accepts a client `at` within ±10 min. The customer cart is local. The partner app shows a red offline banner and Abshir sends an SMS fallback.
- **Android background limits:** Tecno, Infinix, itel and Xiaomi phones (common in the market) kill background apps. The rider app runs a **foreground service** with a persistent notification while online. The partner app needs a high-priority FCM data message, a full-screen intent, and a looping alarm with a custom notification channel and sound. Onboarding asks for battery-optimisation exemption with brand-specific instructions.
- **Phone OTP:** Firebase phone auth is billed per SMS, and delivery to +251 numbers must be tested in week 1. Enable SMS region policy (allow only KE/ET), App Check, and abuse limits. Have Africa's Talking OTP ready as a fallback (custom-token flow).
- **Search:** token search covers prefixes only, not typos. Store tokens per language, and add transliteration tokens for Amharic dish names (e.g. "tibs" / "ጥብስ").
- **File sizes:** Storage rules allow images ≤5 MB (`image/*`) and documents ≤10 MB (`image/*`, `application/pdf`). The client compresses before upload, and the Resize Images extension makes thumbnails.
- **Multi-tenancy:** store staff see only their stores through `storeIds` claims. Claims change only via Functions, which then force a token refresh (`getIdToken(true)` after a signal doc changes). Zones isolate data by `zoneId` on every query.
- **Privacy & deletion:** Kenya Data Protection Act 2019 and Ethiopia's Personal Data Protection Proclamation (2024). Register with the KE ODPC; **verify cross-border transfer and localisation rules for Ethiopia with a lawyer before choosing the `europe-west1` region.** Deletion anonymises PII but keeps financial records for the legal retention period. Rider location history is not stored long term (RTDB keeps only the latest point).
- **Security:** App Check enforced on Functions, Firestore and Storage. Rules deny by default. The customer never sees the rider's live location before assignment or after delivery. The rider sees the customer's phone only after accepting, and the drop address only as an area until accepted.
- **Cold starts:** `minInstances: 1` on `checkout.placeOrder`, `orders.accept`, `dispatch.respondOffer` and webhooks during operating hours (a scheduled scale-to-0 at night is optional).

---

## 6. Build order

Every milestone ends with tests: unit tests for the domain, Functions tests on the Emulator Suite (rules + transitions), and one integration test per flow.

1. **M0 Foundations (wk 1–2)**
   melos workspace, flavors, 3 Firebase projects, `core`/`data`/`ui`/`l10n` packages, theme tokens, AbButton/AbTextField/AbChip/Skeleton/EmptyState/ErrorState, GoRouter shells, Crashlytics, Remote Config, App Check, CI. Region latency test from Moyale. SMS OTP delivery test to +254 and +251.
   Collections: `zones`, `users`. Functions: `users.bootstrap`, `zones.resolve`.

2. **M1 Vertical slice — one COD order end to end in Moyale-KE (wk 3–5)**
   Customer: S01, S04, S05, S06, S08, S09, S10 (plain list), S16, S17, S18, S19 (COD), S23, S24 (status only).
   Partner: R01, R03, R04. Rider: D02, D07, D09–D12. Admin: A01, A03 (read + cancel), seed scripts for stores/riders.
   Collections: `stores` (+categories, items, modifierGroups, members), `orders` (+events, private), `quotes`, `idempotency`, `counters`, `riders`, `offers`, RTDB `riderLocations`.
   Functions: `checkout.quote`, `checkout.placeOrder`, `orders.accept/reject/markReady`, `dispatch` task + `respondOffer`, `delivery.*`, `tasks.acceptTimeout`, `tasks.offerExpiry`, `triggers.onOrderWrite` (FCM).
   Exit: a real customer phone, restaurant phone and rider phone complete an order in the town.

3. **M2 Customer must-haves (wk 6–8)**
   S02, S07, S11–S15, S20, S21, S25, S26, S31, S32, S36, S37, S38, S41, S42, S43; live map tracking + PIN; search tokens; favourites; reorder.
   Functions: `orders.cancelByCustomer`, `users.requestDeletion`, `users.updateProfile`, `sched.lateOrders`, search token triggers.

4. **M3 Partner & rider must-haves (wk 9–11)**
   Partner: R02, R05, R06, R09–R12, R14, R15, R18, R23, R25, alarm + offline banner + SMS fallback (`tasks.unseenOrderAlert`). Tablet layout.
   Rider: D01, D03, D04, D05, D06, D08, D13, D14 (ticket), D15, D20, D21, D23 (cash ledger).
   Admin: A02, A05, A07, A08, A12.
   Functions: `merchants.apply`, `riders.submitApplication`, `training.submitQuiz`, `riders.setOnline`, `stores.setStatus/setAcceptMode`, `tickets.create`, `riders.recordCashDeposit`, `sched.syncRiderGeohash`, `sched.dailyStats`.

5. **M4 Payments & money (wk 12–14)**
   M-Pesa STK + webhooks + status query, S22, wallet (S33) + refunds to wallet, `ledger`, `payouts`, D16 withdrawals via B2C, store settlements (A13), reconciliation report.
   Functions: `payments.*`, `riders.requestWithdrawal`, `sched.payoutBatch`, `tasks.paymentTimeout`, webhooks.

6. **M5 Ethiopia zone (wk 15–16)**
   `moyale-et` zone, ETB, Chapa (telebirr/CBE Birr/M-PESA ET) + webhook, am/om/so translations, Noto Sans Ethiopic fallback, ET legal pages.

7. **M6 Should-haves: trust & ops (wk 17–19)**
   S27 reviews + R19 replies, S28–S30 help & tickets, S29 + R07 + R08 + A10 refund flow with escalation, A04 manual dispatch, A06, A09, A11 vouchers & campaigns, S34 voucher wallet, R16 analytics, D17–D19 rewards/reminders/appeals, rider pickup checklist, Typesense search.

8. **M7 Could-haves**
   S03 onboarding, S40 share deep links, S44 referral, scheduled orders, R13 preview, R20 reports, R21 academy, R26 merchant promotions, multi-store switcher, card payments via Chapa, WhatsApp notifications, IVR order acceptance.


---

## 7. Summary

- **Stack:** Flutter (4 apps, melos) · Riverpod · GoRouter · Firestore + RTDB · Cloud Functions 2nd gen (TS) + Cloud Tasks · FCM · Firebase Auth (phone) · M-Pesa Daraja + Chapa + COD · Africa's Talking SMS · Google Maps.
- **Data:** 40 collections (incl. subcollections) + 1 RTDB tree. 11 hard constraints enforced in transactions.
- **API:** 51 callables, 5 webhook endpoints, 17 jobs/triggers.
- **Riskiest parts:**
  1. Dispatch and live tracking on cheap Android phones with aggressive battery killers and weak networks.
  2. Money correctness across COD, M-Pesa, Chapa, wallet and refunds in two currencies.
  3. Region and data-protection choice (Firestore location is permanent, and Ethiopian data rules are unverified).
- **Design system:** design tokens and component specs for `packages/ui` live in `docs/design/`.
