# StreaksUp

> Small habits. Bigger days.

A responsive web app for habit tracking, built with Flutter and Supabase. It has schedule-aware
streaks, meaningful progress visuals and light gamification.

**Status:** Phase 2 is complete. Every screen of the design works, from phone
to desktop width, in a light and a dark theme. The habits are **demo data in
memory** and reset when the page reloads; only the theme is saved. Phase 3
adds accounts, and Phases 4 to 7 put Supabase behind each feature.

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
   key from `supabase status`.
4. From `apps/streaksup_app`:
   `flutter run -d chrome --dart-define-from-file=../../env/local.json`

## Building for the web

From `apps/streaksup_app`:

```
flutter build web --release --no-web-resources-cdn --dart-define-from-file=../../env/local.json
```

The result is in `build/web`. Pages have real addresses such as `/habits`, so
the web server must answer unknown paths with `index.html`.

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
