# StreaksUp — Development Guidelines

## 1. Workflow per milestone

1. Read the relevant docs (architecture, module, database).
2. Inspect the affected packages. State the plan and the affected modules.
3. Implement **one** milestone at a time, writing tests together with the
   logic.
4. Run `melos run format:check`, `melos run analyze`, `melos run test` and
   `melos run check:boundaries`. All must pass.
5. Update the docs in the same change.
6. Summarize changed files, decisions and remaining work.

A feature is **done** only when it works end to end against the local
Supabase stack, its loading, empty and error states are designed, its
tests pass, and the docs match the code.

## 2. Code style

- `very_good_analysis` with strict casts, strict inference and strict raw
  types, through one root `analysis_options.yaml`.
- `dart format` with the default line length (80).
- Prefer `final class`, `sealed` hierarchies with exhaustive `switch`, and
  `const` constructors.
- **Naming:** files `snake_case.dart`; one public type per file (a small
  private helper may stay with it); Cubit `XCubit` + `XState`; use case
  classes are verbs (`CompleteHabit`); data models are `XModel`;
  implementations are `XRepositoryImpl` and `XRemoteDataSource`.
- No `print`. Use a `Logger` interface from `app_core`, implemented in the
  app.
- No `dynamic` outside JSON parsing. Parse JSON defensively: a missing field
  becomes a `FormatException`, which the data layer maps to
  `UnexpectedFailure`.

## 3. Package rules

- Public API = the barrel file. Export deliberately with `export ... show ...`.
- Never import `package:<other>/src/...`. CI enforces this with
  `tool/check_boundaries.dart`, which scans imports and checks the allowed
  dependency graph from `architecture.md` §5.
- A new dependency needs a one-line justification in the PR description and
  in the package's README.
- Dependency versions use caret ranges. The workspace lockfile is committed.

## 4. State management (Cubit)

- One Cubit per screen (or per independent screen region). The state is
  immutable with `copyWith`, and uses a `sealed` status or a `status` enum
  with explicit cases: `initial/loading/empty/content/failure`.
- Cubits receive use cases (or a repository for simple reads) through
  constructors. They never touch Supabase.
- Cancel stream subscriptions in `close()`.
- No `BuildContext` inside Cubits. Navigation and snackbars are triggered
  with `BlocListener` on one-off effect fields.
- Heavy computation (stats) runs in the Cubit, never in `build`.

## 5. Widgets

- Extract widgets as classes, not `_buildX()` methods. Prefer `const`.
- Pages are thin: a `BlocProvider` wrapper plus a `View` that renders the
  state.
- Every visual value comes from design tokens (`context.colors`,
  `AppTypography.heading`, `context.motion(...)`).
- **No hard-coded user-facing strings (D16).** Every label, message and
  semantics description comes from the package's localizations:
  `context.l10n` for app strings, or `HabitsLocalizations.of(context)` for a
  feature's own strings.
  - Layout per UI package: `l10n.yaml` + `lib/l10n/<package>_en.arb`
    (the template), generated into `lib/src/l10n/`.
  - ARB keys are `lowerCamelCase` and each has an `@key` description for
    translators. Plurals and numbers use ICU syntax
    (`{count, plural, =1{1 day} other{{count} days}}`).
  - Dates and numbers are formatted with `intl` using the current locale.
  - Domain code never produces UI text. Presentation maps a `Failure` or
    enum to a localized string.
  - `melos run l10n` regenerates every package, and CI fails if the
    generated files are stale.
  - Layouts must allow about 40% longer text, which is common in
    translations.

## 6. Testing

| What | Rule |
|---|---|
| Tracking engine | every rule in `domain_models.md` §3 + the worked examples table + DST, leap years and year boundaries; property-style tests (random completion sets: `0 ≤ current ≤ longest ≤ occurrences`) |
| Value objects | valid and invalid boundaries |
| Repositories | mapping round-trips, error → `Failure` mapping, optimistic rollback, in-flight dedupe |
| Cubits | `bloc_test` for every state transition, including failure |
| Widgets | key interactions (tap to complete, form validation); goldens for design-system components |
| RLS | pgTAP: user B cannot select, insert, update or delete user A's rows on any table |
| Journeys | `integration_test`: sign up → create habit → complete → see streak → sign out |

Use `FixedClock` in every time-dependent test. Never call `DateTime.now()`
in domain code.

Coverage target: domain ≥ 95% lines, overall ≥ 80%.

## 7. Supabase workflow

- Local stack: `supabase start` (Docker). `config.jsonc` turns off realtime,
  edge functions and analytics, which we do not use. The app runs with
  `--dart-define-from-file=env/local.json` (git-ignored; an
  `env/example.json` is committed).
- Schema changes: `supabase migration new <name>`, write the SQL, then run
  `supabase db reset` locally, run `supabase test db`, and commit.
- Never commit service-role keys. The app only ever has the **publishable**
  key (Supabase's new name for the anon key).
- Generated types are not used. Models are written by hand.

## 8. Git

- `main` is always green. Use feature branches named `phase-N/<topic>`.
- Conventional commits (`feat(tracking): …`, `fix(habits): …`).
- Secrets (`env/*.json` except the example, `google-services.json`, etc.)
  are git-ignored.
