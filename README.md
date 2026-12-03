# 🛵 Abshir — Food Delivery Platform (Flutter monorepo)

> **Good Food • A Brighter Day.** A four-app food-delivery platform for the twin border town of Moyale (Kenya 🇰🇪 / Ethiopia 🇪🇹), designed before a line of code was written and built as one Flutter workspace.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-00B4AB)
![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black)
![CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)

**Status:** milestone M0 (foundations) done — architecture, design system, domain model, fake data layer and app shells. Firebase wiring starts in M1. See the [build log](docs/build-log.md).

---

## 📱 Four apps, one codebase

| App | Who uses it | Platforms | Routed screens |
|---|---|---|---|
| `apps/customer` | People ordering food | Android · iOS · Web | 42 |
| `apps/partner` | Restaurants managing orders and menus | Android · iOS | 25 |
| `apps/rider` | Drivers picking up and delivering | Android · iOS | 23 |
| `apps/admin` | Operations team | Web | 15 |

Every screen in the inventory already has a route; screens not built yet show a placeholder with their screen ID, so the navigation map is complete from day one.

## 🧱 Architecture

```
apps/
  customer/   partner/   rider/   admin/      ← thin apps: screens + routing
packages/
  core/       domain: entities, business rules, repository contracts (pure Dart, no Flutter)
  data/       repository implementations (seeded fake engine now, Firebase next)
  ui/         design system: generated tokens, Material 3 theme, 30 components
  ui/example/ component gallery
  l10n/       strings (ARB) — no hard-coded copy anywhere
tools/        gen_tokens.dart · contrast.py
docs/         architecture, data model, API, design specs, Firebase rules, build log
```

- **Clean Architecture:** apps depend on `core` contracts, never on Firebase directly, so the backend can be swapped or faked in tests.
- **Riverpod + GoRouter** in every app.
- **Domain highlights (`core`):** money in integer minor units (KES / ETB), cart with store-replacement guard, menu modifier validation, order and delivery state machines, ETA estimates, delivery zones.
- **Fake order engine (`data`):** quote rules, idempotent order placement, restaurant accept/reject/ready, rider offers and stages, and a 4-digit hand-over PIN — so all three sides can be developed and tested before the backend exists.
- **Draft Firebase security rules and indexes** in [`docs/firebase/`](docs/firebase).

Full design: [docs/architecture.md](docs/architecture.md).

## 🎨 Design system

- Design tokens live in [`docs/design/tokens.json`](docs/design/tokens.json); `tools/gen_tokens.dart` generates the Dart tokens, and **CI fails if they drift**.
- **Automated WCAG AA contrast check** on every colour pair (`tools/contrast.py`).
- **30 components** (buttons, fields, chips, steppers, cards, order widgets, scaffolding…) with every state.
- A **component gallery** (`packages/ui/example`) with a text-size switch (1.0× / 1.3× / 2.0×); tests render it at all three sizes and check tap-target labels.
- Accessibility first: large-text layouts, reduce-motion support, semantic labels.

Spec: [docs/design/components.md](docs/design/components.md).

## ✅ Quality

GitHub Actions runs on every push: token drift · contrast · l10n drift · `dart format` · `flutter analyze` (fatal infos) · all tests.

The tests already caught and fixed real layout bugs, for example card headers overflowing on a 390 px phone and text clipping at 2× font size.

## 🚀 Run it

```bash
flutter pub get
```

```bash
cd apps/customer && flutter run
```

```bash
cd packages/ui/example && flutter run -d chrome
```

After changing design tokens:

```bash
dart run tools/gen_tokens.dart
```

```bash
python tools/contrast.py docs/design/tokens.json
```

After changing strings:

```bash
cd packages/l10n && flutter gen-l10n
```

---

Built by [Abdulhaliim Ibrahim Oko](https://abdulhalimalghabry.github.io) · [LinkedIn](https://www.linkedin.com/in/abdulhaliim-ibrahim-oko-851bbb386/) · [GitHub](https://github.com/abdulhalimalghabry)
