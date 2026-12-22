# StreaksUp

> Small habits. Bigger days.

A habit tracker built with Flutter and Supabase. It has schedule-aware
streaks, meaningful progress visuals and light gamification.

**Status:** Phase 2 (design system and app shell) is complete. The app has its
components, both themes, splash, onboarding and navigation; the four tabs are
still placeholders. Phase 3 adds accounts.

## Repository layout

```
apps/streaksup_app/            Flutter app: composition root, router, shell
packages/core/                 app_core · design_system · app_database (reserved)
packages/integrations/         supabase_client · notifications
packages/features/             auth · habits · tracking · analytics · challenges · achievements · profile
supabase/                      migrations, seed.sql (local only), config.jsonc
docs/                          product, architecture and design documentation
```

## Getting started

You need Flutter 3.47.6, Docker, and the Supabase CLI
(`npm install -g supabase`).

1. `flutter pub get`
2. `supabase start`
3. Copy `env/example.json` to `env/local.json` and paste in the publishable
   key from `supabase status`. `10.0.2.2` is how the Android emulator reaches
   your computer; use your computer's network address for a real phone.
4. From `apps/streaksup_app`:
   `flutter run --dart-define-from-file=../../env/local.json`

## Checks

CI runs all of these, from the repository root:

| Command | Purpose |
|---|---|
| `dart run melos run format:check` | formatting |
| `dart run melos run analyze` | static analysis |
| `dart run melos run check:boundaries` | package dependency rules |
| `dart run melos run test` | every test |
| `dart run melos run l10n` | regenerate localizations after editing an ARB file |

## Documentation

| Doc | Contents |
|---|---|
| [product_vision.md](docs/product_vision.md) | vision, principles, MVP scope |
| [architecture.md](docs/architecture.md) | layers, dependency graph, DI, errors, time handling, decisions log |
| [modules.md](docs/modules.md) | per-package responsibilities and public APIs, navigation map |
| [database.md](docs/database.md) | schema, constraints, RLS, functions, migration plan |
| [domain_models.md](docs/domain_models.md) | entities, value objects, tracking engine rules, gamification |
| [application_flows.md](docs/application_flows.md) | user journeys and state handling |
| [design_system.md](docs/design_system.md) | colour, type, spacing, motion, components |
| [development_guidelines.md](docs/development_guidelines.md) | conventions, testing, workflow |
| [implementation_roadmap.md](docs/implementation_roadmap.md) | phases, exit criteria, open questions |

## Stack

Flutter · Dart · flutter_bloc (Cubit) · go_router · Supabase (Postgres,
Auth, RLS) · Dart pub workspaces + Melos.
