# StreaksUp

> Small habits. Bigger days.

A habit tracker built with Flutter and Supabase. It has schedule-aware
streaks, meaningful progress visuals and light gamification.

**Status:** Phase 0 (architecture and product documentation) is complete
and waiting for review. No application code yet.

## Repository layout

```
apps/streaksup_app/            Flutter app: composition root, router, shell
packages/core/                 app_core · design_system · app_database (reserved)
packages/integrations/         supabase_client · notifications
packages/features/             auth · habits · tracking · analytics · challenges · achievements · profile
supabase/                      migrations, seed.sql (local only), config.toml
docs/                          product, architecture and design documentation
```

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
