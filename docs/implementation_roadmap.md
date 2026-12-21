# StreaksUp — Implementation Roadmap

Each phase ends with its **exit criteria** met and a review before the next
phase starts.

## Phase 0: Product and architecture documentation ✅ (this phase)

Docs: product vision, architecture, modules, database, domain models,
application flows, design system, guidelines, roadmap. The repository
skeleton exists.
**Exit:** decisions D1–D15 and open questions O1–O7 have been reviewed by
the product owner.

## Phase 1: Monorepo foundation

1. Toolchain: resolve D1 (`flutter upgrade`), `dart pub global activate
   melos`, install Supabase CLI, fix Android `cmdline-tools` and licences.
2. Root `pubspec.yaml` (workspace + melos scripts), `analysis_options.yaml`,
   `.gitignore`, `env/example.json`.
3. `flutter create` the app (`org: io.streaksup`, platforms: android, ios).
4. Create packages with their barrels and module stubs: `app_core` (with
   `LocalDate`, `Clock`, `Result`, `Failure`, all tested), `design_system`
   (skeleton + theme infrastructure), `supabase_client`, `notifications`
   (skeleton), and the seven feature packages (empty barrels).
5. App: `bootstrap.dart`, `AppComposition`, `GoRouter` with placeholder
   routes, light/dark theme switching.
6. `tool/check_boundaries.dart` + melos scripts.
7. `supabase init`, `config.toml`, start the local stack.
8. GitHub Actions CI: format, analyze, test, boundaries.

**Exit:** `melos bootstrap`, `analyze`, `test` and `check:boundaries` are
green; the app launches on an Android emulator and shows themed
placeholder routes.

## Phase 2: Design system and app shell

Tokens (colour, type, spacing, radii, elevation, motion), both themes,
bundled fonts, icon set (D14), the full component library with golden
tests, the app shell with animated bottom navigation, splash, onboarding,
page transitions, and reduced-motion support. Add a hidden
**component gallery route** (debug builds only) for visual QA.
**Exit:** goldens in light/dark/1.5× text; the gallery reviewed on a device.

## Phase 3: Authentication

Migration `profiles`; `auth` feature (email sign-up/sign-in, Google native,
reset with deep link, session persistence, sign-out); router guards; pgTAP
RLS tests for profiles.
**Exit:** all auth flows from `application_flows.md` §3 work against local
Supabase; Cubit + repository tests pass.

## Phase 4: Habit management

Migrations `habits`, `habit_schedules`, `create_habit` RPC; `habits` feature
(domain, data, list, editor, archive/restore/delete, reorder);
`reminder_time` stored (scheduling in Phase 6).
**Exit:** CRUD end to end, RLS tests, domain validation tests, editor widget
tests.

## Phase 5: Tracking engine

Migration `habit_completions` + validation trigger. Pure engine
(`OccurrenceCalculator`, `StreakCalculator`, stats, day progress) with the
full test suite **written first**. Completion repository (optimistic,
deduped), Today page with the completion animation, habit detail with stats
and month calendar, historical edits.
**Exit:** engine coverage ≥ 95%; all worked examples pass; the duplicate tap
test passes; Today works end to end.

## Phase 6: Dashboard polish, analytics, profile basics → **MVP**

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
handling), accessibility audit, localization setup, crash reporting
(provider is O6), app icon and native splash, release signing and flavors
(dev/prod Supabase projects), store metadata, documentation refresh.
Offline groundwork: `app_database` + outbox spike (D3).

---

## Open questions for the product owner

| # | Question | Proposed default |
|---|---|---|
| O1 | Flutter upgrade (D1-A) or pin older packages (D1-B)? | **Upgrade** |
| O2 | Email confirmation required at sign-up? | **On** in production, off locally |
| O3 | Challenge success threshold? | **80%** of scheduled occurrences |
| O4 | Icon set: Phosphor (D14) or Material Symbols? | **Phosphor** |
| O5 | Languages at launch? | English only; l10n infrastructure in Phase 8 |
| O6 | Crash reporting / analytics provider? | Decide in Phase 8 (Sentry is a candidate) |
| O7 | Back-filling limit: can users edit any past date, or only the last N days? | Any date in `[startDate, today]` |
