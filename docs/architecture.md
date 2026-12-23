# StreaksUp — Architecture

Status: current up to Phase 2. Decisions marked **⚑ DECISION**
change the original brief or fill a gap in it. They are collected in §11.

---

## 1. Goals

| Goal | How the architecture serves it |
|---|---|
| Correct streaks and stats | The tracking engine is pure Dart, deterministic, uses an injected clock and is unit-tested |
| Independent features | One Dart package per feature, with one public barrel file each |
| Replaceable backend | Domain owns repository contracts; Supabase lives only in `data/` |
| Future offline support | Repositories own an in-memory cache and expose streams; they are the only place that knows where data comes from |
| Premium UI | One `design_system` package owns every token, component and motion curve |
| Low ceremony | Manual constructor injection, plain Dart models, no code generation |

## 2. Environment baseline (checked 2026-12-21)

| Tool | Version | Notes |
|---|---|---|
| Flutter | 3.47.6 stable | |
| Dart | 3.13.5 | Pub workspaces available (≥ 3.6) |
| Melos | 8.11.1 | Workspace dev dependency, so `dart run melos` works with no global install |
| Supabase CLI | 3.7.0 | `npm install -g supabase` |
| Docker | 29.9.3 | Required by `supabase start` |
| Node | 24.21 | Optional (`npx supabase`) |
| Android SDK | 36, 37 | `cmdline-tools` missing: `flutter doctor` warns, but builds work |
| Java/JDK | not on PATH | Android Studio's bundled JBR is enough |
| iOS | n/a | Windows host: iOS builds need macOS or CI later |

**✔ DECISION D1: stay on the installed SDK and pin.** The newest
`flutter_bloc` (9.1.3+), `bloc` (9.2.3), `bloc_test` (10.0.2) and
`very_good_analysis` (11.1.0) need Dart ^3.14, but the installed SDK is
3.13.5. **Approved:** keep Flutter 3.47.6 / Dart 3.13.5 and pin the packages
below. `go_router` is held back too, for a different reason (D18).

| Package | Pinned to | Constraint |
|---|---|---|
| `bloc` | 9.2.2 | `>=9.2.2 <9.2.3` |
| `flutter_bloc` | 9.1.2 | `>=9.1.2 <9.1.3` |
| `bloc_test` | 10.0.1 | `>=10.0.1 <10.0.2` |
| `very_good_analysis` | 11.0.0 | `>=11.0.0 <11.1.0` |

Root `environment: sdk: ^3.13.0`. Every other planned package (`go_router`
17.x, `supabase_flutter` 2.x, `fl_chart` 1.x, `flutter_local_notifications`
23.x, `google_sign_in` 7.x, `timezone`, `flutter_timezone`) supports Dart
3.13 at its latest version, so they use ordinary caret ranges. When the
team upgrades the SDK, remove the upper bounds in one change.

## 3. Layering inside a feature

```
presentation  ──depends on──▶  domain  ◀──implements──  data
 (Flutter, Cubits,              (pure Dart:              (Supabase,
  pages, widgets)                entities, rules,         models, mappers,
                                 repo contracts,          data sources,
                                 use cases)               repo impls)
```

| Layer | May import | Must not import |
|---|---|---|
| `domain/` | `dart:*`, `app_core`, other features' **public domain** types | Flutter, Supabase, `data/`, `presentation/` |
| `data/` | domain, `supabase_client`, `app_core` | `presentation/` |
| `presentation/` | domain, `design_system`, `flutter_bloc`, `app_core` | `data/`, Supabase |
| `<feature>_module.dart` | all three (it wires them) | other features' `src/` |

### Use cases

Use cases exist where there is real orchestration or a business rule, such
as `CompleteHabit` (validates date, schedule and start date, then writes) or
`CalculateStreak`. Plain pass-through reads (`GetHabits` that only calls
`repository.getHabits()`) are allowed when they keep Cubits away from the
repository. They stay one-method classes with a `call` method. We do not
create use cases just to match a pattern.

## 4. Package map

```
packages/
  core/
    app_core/          pure Dart: LocalDate, Weekday, Clock, Result, Failure
    design_system/     Flutter: tokens, themes, motion, components, fonts
    app_database/      RESERVED for a local store (offline phase), see D3
  integrations/
    supabase_client/   Supabase init, config, error→Failure mapping
    notifications/     local notification scheduling (adapter)
  features/
    auth/  habits/  tracking/  analytics/  challenges/  achievements/  profile/
apps/
  streaksup_app/       composition root, router, bootstrap
```

Responsibilities are listed per package in `modules.md`.

## 5. Package dependency graph

Arrows point to the package being depended on. The graph has no cycles.

```
                         ┌──────────────── streaksup_app ────────────────┐
                         │  (depends on every package below; wires them) │
                         └────────────────────────────────────────────────┘
 features
   auth ─────────┐
   profile ──────┤
   habits ───────┤
   tracking ─────┼──▶ habits
   analytics ────┼──▶ tracking, habits
   challenges ───┼──▶ tracking, habits
   achievements ─┼──▶ tracking, habits
                 ▼
 core / integrations
   design_system      (Flutter only; no internal deps)
   supabase_client ──▶ app_core
   notifications ────▶ app_core
   app_core           (pure Dart; no internal deps)
```

Every feature depends on `app_core` and `design_system`. Features with a
remote data source also depend on `supabase_client`. **No feature depends
on `notifications`.** Features declare a port, and the app supplies the
adapter (§7).

### Rules (enforced in review, and by a CI script in Phase 1)

1. A package imports other workspace packages **only** through their barrel
   (`package:habits/habits.dart`). Importing `package:x/src/...` from outside
   `x` is forbidden.
2. Features never depend on `auth`. The current user is available to data
   sources through the Supabase session, and the database sets
   `user_id default auth.uid()` (see `database.md`).
3. Features never depend on `go_router`. Pages take navigation **callbacks**
   (`onHabitSelected`, `onCreateHabit`). The app router owns every path.
4. Features never depend on each other's `data/` or `presentation/`. A
   feature may export a widget for another to embed, but the app composes it.
5. `app_core` stays pure Dart and small. Something moves into it only when at
   least two packages need it *and* it is not feature-specific.
6. The design system knows nothing about habits. `HabitTile` takes primitive
   props (title, icon, colour, completed, streak), not a `Habit` entity.

## 6. Composition and dependency injection

Manual constructor injection only. There is no service locator, `get_it` or
DI framework.

Each feature exposes one **module** class: a plain object that builds its
own graph from what it is given and offers factories to the app.

```dart
// packages/features/habits/lib/src/habits_module.dart
final class HabitsModule {
  HabitsModule({required SupabaseClient supabase, required Clock clock})
      : repository = HabitRepositoryImpl(
          HabitRemoteDataSource(supabase),
          clock: clock,
        );

  final HabitRepository repository; // shared with dependent features

  HabitListCubit createHabitListCubit() =>
      HabitListCubit(watchHabits: WatchHabits(repository));

  Widget habitListPage({required void Function(HabitId) onHabitSelected}) =>
      BlocProvider(
        create: (_) => createHabitListCubit()..start(),
        child: HabitListPage(onHabitSelected: onHabitSelected),
      );
}
```

```dart
// apps/streaksup_app/lib/app/composition/app_composition.dart
final class AppComposition {
  AppComposition._(...);

  static Future<AppComposition> create(AppConfig config) async {
    final supabase = await SupabaseBootstrap.initialize(config.supabase);
    const clock = SystemClock();
    final auth = AuthModule(supabase: supabase);
    final habits = HabitsModule(supabase: supabase, clock: clock);
    final tracking = TrackingModule(
      supabase: supabase, clock: clock, habits: habits.repository);
    // ...
  }
}
```

- Modules are created **once** in `bootstrap.dart` and live for the whole
  app. Repositories, which hold caches, are singletons *because the
  composition root creates them once*, not because of a global.
- Cubits are created per page by `BlocProvider` through module factories,
  and closed automatically.
- App-wide Cubits (session, theme) are provided above `MaterialApp.router`.
- On sign-out, composition calls `clear()` on every cache-holding repository.

## 7. Ports and adapters (cross-cutting side effects)

When a feature needs a side effect owned elsewhere, it **declares an
interface in its own domain**, and the app supplies the implementation.

| Port (declared in) | Adapter (wired in app) | Why |
|---|---|---|
| `HabitReminderScheduler` (habits) | wraps `notifications.LocalNotificationService` | habits stays testable and free of platform plugins |
| `Stream<CompletionEvent>` (exposed by tracking) | app subscribes and calls achievements' `EvaluateAchievements` | achievements does not poll; no event bus, just one explicit subscription in composition |
| `SignOutAction` (callback into profile) | `auth.signOut` | profile does not depend on auth |

## 8. Data flow and state

```
Supabase ⇄ RemoteDataSource ⇄ RepositoryImpl (in-memory cache + StreamController)
                                   │ Stream<List<Habit>>, Future<Result<T>>
                                   ▼
                              Use cases ─▶ Cubit ─▶ State ─▶ Widgets
```

- **Reads.** A repository loads from remote into its cache and pushes
  updates on a broadcast stream. Screens watch streams, so creating or
  completing a habit on one screen updates every other screen without
  refetching.
- **Writes.** Completion toggles are **optimistic**. The repository updates
  the cache at once, sends the write, and rolls back and reports a `Failure`
  if the write fails. A per-`(habitId, date)` in-flight guard ignores repeated
  taps, and the database's unique constraint is the final guard against
  duplicates.
- **Offline path (later).** The cache becomes a local store (`app_database`)
  with an outbox. Only `data/` changes.

### Errors

`app_core` defines a small sealed hierarchy:

```dart
sealed class Failure { const Failure(this.message); final String message; }
final class NetworkFailure extends Failure { ... }      // offline, timeout
final class AuthFailure extends Failure { ... }         // expired/invalid session
final class NotFoundFailure extends Failure { ... }
final class ConflictFailure extends Failure { ... }     // unique violation
final class ValidationFailure extends Failure { ... }   // domain rule broken
final class UnexpectedFailure extends Failure { ... }

sealed class Result<T> { ... }  // Success<T>(value) | Err<T>(failure)
```

The data layer catches `PostgrestException`, `AuthException`,
`SocketException` and timeouts, and maps them **once** in
`supabase_client.mapToFailure`. Domain and presentation never see raw
exceptions. Cubits turn a `Failure` into a user-facing state, and copy for
messages comes from presentation, not from `Failure.message`.

**⚑ DECISION D2:** A hand-written `Result`/`Failure` instead of exceptions
or `fpdart`. It adds no dependency, `switch` checks every case, and the
whole thing is about 40 lines.

## 9. Time and dates (critical for tracking)

- **Business logic never uses `DateTime` for calendar logic.** `app_core`
  provides `LocalDate` (year, month, day, comparable, with `addDays` and
  `weekday`) built on UTC arithmetic internally, so DST can never shift a day.
- **"Today"** is the device's local civil date: `clock.today()`.
  `Clock` is injected everywhere, and tests use `FixedClock`.
- **Completions store the user's local date** (`completed_on date`) plus an
  audit timestamp (`completed_at timestamptz`). Streaks are computed on
  `completed_on`, so travel and DST cannot break them.
- `profiles.timezone` (IANA, e.g. `Asia/Kolkata`) is recorded for future
  server-side work such as reminders and edge functions. The client stays
  the authority for "today" in the MVP.

## 10. Workspace tooling

**⚑ DECISION D4: pub workspaces + Melos 8, with no `melos.yaml`.** Since
Melos 7, configuration lives under a `melos:` key in the **root
`pubspec.yaml`**, built on native Dart pub workspaces, and `melos.yaml` is
no longer read. We follow the current toolchain instead of the brief's
file name.

```yaml
# /pubspec.yaml (root)
name: streaksup_workspace
publish_to: none
environment:
  sdk: ^3.13.0        # D1: pinned to the installed SDK
workspace:
  - apps/streaksup_app
  - packages/core/app_core
  - packages/core/design_system
  - packages/integrations/supabase_client
  - packages/integrations/notifications
  - packages/features/auth
  # ...
dev_dependencies:
  melos: ^8.11.0
melos:
  scripts:   # analyze, format, format:check, test, check:boundaries, l10n
```

The root `pubspec.yaml` holds the full list. The allowed dependency graph is
encoded in `tool/boundaries.dart`; change it together with §5.

Each member package sets `resolution: workspace`. The workspace shares one
lockfile and one resolution, which rules out version drift between packages.

**Linting:** `very_good_analysis` from one root `analysis_options.yaml` that
every package includes. `public_member_api_docs` is turned off at first and
turned back on for the barrel APIs in Phase 8.

## 11. Decisions log

| ID | Decision | Alternatives considered |
|---|---|---|
| D1 | ✔ Stay on Dart 3.13.5; pin `bloc` 9.2.2, `flutter_bloc` 9.1.2, `bloc_test` 10.0.1, `very_good_analysis` 11.0.0 | Upgrade Flutter |
| D2 | Hand-written `Result`/`Failure` | Exceptions everywhere; `fpdart` |
| D3 | **`app_database` is reserved, not created in Phase 1.** The MVP has no local database, and an empty package would be an unnecessary abstraction. It is built in the offline phase (local store + outbox). Until then, the theme choice uses `shared_preferences` inside the owning feature's data layer | Create now with Drift or Isar (premature) |
| D4 | Pub workspaces + Melos 8 config in root `pubspec.yaml` | `melos.yaml` (unsupported in Melos ≥ 7) |
| D5 | Features take navigation callbacks; only the app imports `go_router` | Each feature exports `GoRoute`s (couples features to the router) |
| D6 | Schedules are **versioned** (`habit_schedules` with `effective_from`) so editing a schedule never rewrites past streaks | Single schedule on `habits` (historical streaks change when the schedule is edited) |
| D7 | Streaks count scheduled occurrences. Today counts only once it is completed and does not break a streak while pending. Completions on unscheduled days are kept as "extra" and do not affect streaks | Calendar-day streaks |
| D8 | Habit colour and icon are stored as **token keys** (`'coral'`, `'run'`), not hex values or code points | Hex in DB (ties data to one theme, breaks dark mode) |
| D9 | `user_statistics` is a **SQL view** (derived) in the MVP, not a table | Trigger-maintained table (redundant state) |
| D10 | Achievements are evaluated in the client domain and written to `user_achievements` under RLS. They are personal and non-competitive, so client evaluation is acceptable; it can move to an edge function later | Server-side evaluation from day one |
| D11 | *Reopened by D24, to settle in Phase 3.* Google sign-in was planned with the native `google_sign_in`. In a browser, `signInWithOAuth` is the usual way | |
| D12 | Fonts are **bundled** assets (Manrope + Inter, OFL), not `google_fonts` | Runtime font fetching (network dependency, layout flash) |
| D13 | Feature data sources depend on `supabase_client`, which re-exports `SupabaseClient`, so the Supabase version is pinned in one place | Each feature depends on `supabase_flutter` directly |
| D14 | *Replaced by D24.* Phosphor icons | Material Symbols |
| D16 | ✔ **Localization from Phase 1.** English only at launch, but no hard-coded user-facing strings. Each package with UI owns its ARB files and its generated localizations class (`HabitsLocalizations`, …), built with Flutter's official `gen-l10n`. Generated files are committed, and CI checks they are up to date. The app registers every delegate and declares `supportedLocales`. Adding a language means adding `*_<locale>.arb` files, with no code changes. This is the one code generation step we accept, because it is official tooling and gives type-safe strings | One app-level ARB (breaks package boundaries); plain string constants (makes adding a language later a rewrite) |
| D17 | ✔ **Edit window = 7 days.** Completions can be added or undone only for today and the 6 days before it. Older days are read-only. A habit's start date must be within the same window or in the future | Any date since the habit started |
| D18 | **`go_router` 17.x, not 18.x.** Version 18 looks for `MaterialApp` from the new `material_ui` package. With the `MaterialApp` built into Flutter 3.47 it finds none and drops the Material page transitions. Move to `go_router` 18 and `material_ui` together, when we upgrade the SDK | Move the whole app to `material_ui` now |
| D19 | **Application id `io.streaksup.app`** on Android and iOS. It cannot change after the first store release | The generated `io.streaksup.streaksup_app` |
| D20 | **Feature modules appear with their first dependency.** In Phase 1 only `ProfileModule` exists, because only the theme choice needs one. An empty module class would be dead code | Seven empty stubs |
| D21 | *Replaced by D24.* **Phosphor as bundled font files, without the `phosphor_flutter` package.** Its icon class extends Flutter's `IconData`, which is `final` since Flutter 3.47, so the package does not compile. `AppIcons` and `HabitIcon` name only the glyphs we use, which also lets the build strip the rest from the fonts | Wait for a new release; another icon set |
| D22 | **Pages change without a transition**, as in the design. `package:animations` and `flutter_animate` are not used | Fades or slides between pages |
| D23 | **Goldens are made and checked on Windows**, in a CI job of their own, and must match exactly. They use the real fonts. Other systems skip them: Linux smooths edges differently, by more than a wrong letter changes, so no tolerance can tell the two apart | A tolerance on Linux; the blocky test font |
| D24 | ✔ **A responsive web app that copies the Figma Make design exactly.** The design is the source of truth for layout, colours, type, icons and copy. Android and iOS stay possible, but nothing is designed for them first | The mobile app of the first Phase 2 |
| D25 | **Demo data sits behind the repository contracts.** `DemoHabitRepository` and `DemoCompletionRepository` keep the design's data in memory, and the app says that it is demo data. Each later phase swaps one for Supabase in the module, with no change to Cubits or pages | Waiting for the backend; data in widgets |
| D26 | **`path_parsing` reads the icons' SVG paths.** It is small and has no dependencies. `flutter_svg` would add an XML parser for icons that are one path each | `flutter_svg`; an icon font |
| D27 | **Text and boxes follow CSS layout** (`AppText`, `Box`, `PixelSnap`): exact line heights, letter spacing after each letter, edges on whole pixels. Without them, small roundings add up to visible shifts | Accepting the shifts |
| D28 | **Path addresses** (`/habits`), not `/#/habits`. The web server must answer unknown paths with `index.html` | Hash addresses |
| D15 | Layout changes from the brief: a Cubit and its state share `presentation/cubit/` (no `state/` folder); the app gets a `shell/` folder for the navigation around the pages; `analytics` has no `data/` until it needs one; `supabase/seed.sql` is a **file**, not a folder; there is no `melos.yaml` (D4) | Follow the brief's tree literally |

## 12. Testing architecture (summary)

| Layer | Tooling | Location |
|---|---|---|
| Domain (pure Dart) | `package:test` | `<feature>/test/domain/` |
| Data | `mocktail` fakes of data sources; mapping round-trips | `<feature>/test/data/` |
| Cubits | `bloc_test` | `<feature>/test/presentation/` |
| Widgets | `flutter_test` + a `pumpApp` helper from `design_system` test utils | `<feature>/test/presentation/` |
| Database | SQL tests through the Supabase CLI (`supabase test db`, pgTAP) for RLS | `supabase/tests/` |
| Journeys | `integration_test` against a local Supabase stack | `apps/streaksup_app/integration_test/` |

See `development_guidelines.md` §6 for the testing rules.
