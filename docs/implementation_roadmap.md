# StreaksUp — Implementation Roadmap

Each phase ends with its **exit criteria** met and a review before the next
phase starts.

## Phase 0: Product and architecture documentation ✅ (this phase)

Docs: product vision, architecture, modules, database, domain models,
application flows, design system, guidelines, roadmap. The repository
skeleton exists.
**Exit:** decisions D1–D17 and open questions O1–O7 have been reviewed by
the product owner.

## Phase 1: Monorepo foundation ✅ (2026-12-22)

1. Toolchain: pin versions per D1 (Dart 3.13.5), `dart pub global activate
   melos`, install Supabase CLI. (Android `cmdline-tools` is still missing.
   Builds work without it.)
2. Root `pubspec.yaml` (workspace + melos scripts), `analysis_options.yaml`,
   `.gitignore`, `env/example.json`.
3. `flutter create` the app (`org: io.streaksup`, platforms: android, ios).
4. Create packages with their barrels (modules follow D20): `app_core` (with
   `LocalDate`, `Clock`, `Result`, `Failure`, all tested), `design_system`
   (skeleton + theme infrastructure), `supabase_client`, `notifications`
   (contract only; the plugin arrives in Phase 6), and the seven feature
   packages. `profile` already has the theme choice.
   Set up `gen-l10n` for the app and each UI package, with an English template
   ARB (D16), plus a `melos run l10n` script and a `.gitattributes` file
   (`* text=auto eol=lf`).
5. App: `bootstrap.dart`, `AppComposition`, `GoRouter` with placeholder
   routes, light/dark theme switching.
6. `tool/check_boundaries.dart` + melos scripts.
7. `supabase init`, `config.jsonc`, start the local stack.
8. GitHub Actions CI: format, analyze, test, boundaries.

**Exit:** `melos bootstrap`, `analyze`, `test` and `check:boundaries` are
green; the app launches on an Android emulator and shows themed
placeholder routes.

## Phase 2: Design system and app shell ✅ (2026-12-23)

The first version was rejected: it was a mobile app with a look of its own.
The product is a **responsive web app** that copies the product owner's Figma
Make design exactly (D24).

Tokens, both themes, bundled fonts, the design's own icons, the components,
the shell (sidebar, icon rail, bottom bar) and every screen of the design:
overview, habits, habit details and editor, calendar, analytics, challenges,
achievements, settings and the auth preview. Data is demo data in memory
behind the repository contracts (D25).
**Exit:** 74 screenshots at 390, 820, 1100 and 1440 px, light and dark, match
the design apart from text smoothing; the main flows work in a browser.

## Phase 3: Authentication

Migration `profiles`; `auth` feature behind the existing screens (email
sign-up/sign-in, Google, reset with a link, session persistence, sign-out); router guards; pgTAP
RLS tests for profiles.
**Exit:** all auth flows from `application_flows.md` §3 work against local
Supabase; Cubit + repository tests pass.

## Phase 4: Habit management

The screens exist since Phase 2. This phase replaces `DemoHabitRepository`.

Migrations `habits`, `habit_schedules`, `create_habit` RPC; `habits` feature
(domain, data, list, editor, archive/restore/delete, reorder);
`reminder_time` stored (scheduling in Phase 6).
**Exit:** CRUD end to end, RLS tests, domain validation tests, editor widget
tests.

## Phase 5: Tracking engine

The screens and `HabitLog` exist since Phase 2. This phase replaces
`DemoCompletionRepository` and moves the rules to versioned schedules.

Migration `habit_completions` + validation trigger. Pure engine
(`OccurrenceCalculator`, `StreakCalculator`, stats, day progress) with the
full test suite **written first**. Completion repository (optimistic,
deduped), Today page with the completion animation, habit detail with stats
and month calendar, historical edits.
**Exit:** engine coverage ≥ 95%; all worked examples pass; the duplicate tap
test passes; Today works end to end.

## Phase 6: Dashboard polish, analytics, profile basics → **MVP**

The charts, heatmap and settings exist since Phase 2.

Insights (overview, bar chart, trend, heatmap, per-habit), profile (edit,
theme, week start, sign out, delete account RPC), local reminders through
the notifications adapter, the first integration test journey.
**Exit:** all 12 MVP items in `product_vision.md` §5 are met; integration
journey green.

## Phase 7: Challenges and achievements

Gamification migration and seed; achievements engine, XP and level;
unlock overlay; challenges (templates, custom, progress, finish rule).

## Phase 8: Production readiness

Performance profiling (60 fps target), security review (RLS audit, key
handling), accessibility audit, crash reporting
(provider is O6), app icon and native splash, release signing and flavors
(dev/prod Supabase projects), translation workflow for additional languages, store metadata, documentation refresh.
Offline groundwork: `app_database` + outbox spike (D3).

---

## Resolved product decisions (2026-12-21)

| # | Question | Decision |
|---|---|---|
| O1 | Flutter upgrade or pin older packages? | **Pin** (D1): stay on Dart 3.13.5 |
| O2 | Email confirmation at sign-up? | **On** in production, off locally |
| O3 | Challenge success threshold? | **80%** of scheduled occurrences |
| O4 | Icon set? | The icons of the Figma Make design (D24, replaces Phosphor) |
| O5 | Languages at launch? | **English only**, with localization infrastructure from Phase 1 (D16) |
| O6 | Crash reporting / analytics provider? | *Open*: decide in Phase 8 (Sentry is a candidate) |
| O7 | How far back can users edit? | **Last 7 days**: today + the 6 days before it (D17) |
