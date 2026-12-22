# StreaksUp — Modules and Package Responsibilities

Each section lists the package's **responsibility**, its **public API**
(what its barrel exports), its **dependencies**, and what it **does not**
own. Anything not exported is private to the package.

Standard feature layout (from the brief; changes are noted per package):

```
<feature>/
  lib/
    <feature>.dart                 # barrel: the only public entry point
    src/
      domain/{entities,value_objects,repositories,use_cases}/
      data/{models,data_sources,repositories}/
      presentation/{pages,widgets,cubit}/
      <feature>_module.dart
  test/{domain,data,presentation}/
  l10n.yaml + lib/l10n/<feature>_en.arb   # UI packages only (D16)
  pubspec.yaml                     # resolution: workspace
```

> **State location (layout change):** the brief lists `presentation/cubit/`
> and `presentation/state/` separately. A Cubit and its state class are
> tightly coupled and always change together, so we keep them side by side
> in `presentation/cubit/` (`habit_list_cubit.dart` + `habit_list_state.dart`).
> `presentation/state/` is not created.

---

## Core

### `app_core` (pure Dart)

**Owns:** primitives with no feature meaning that several packages share.

| Export | Purpose |
|---|---|
| `LocalDate` | Civil date (y/m/d), DST-safe arithmetic, `weekday`, ISO parse/format |
| `Weekday` | enum mon…sun with ISO numbering (1–7) |
| `LocalTimeOfDay` | hour/minute, for reminders (pure Dart, not Flutter's `TimeOfDay`) |
| `Clock`, `SystemClock`, `FixedClock` | injectable time source; `today()` returns `LocalDate` |
| `Result<T>`, `Success`, `Err` | typed outcome |
| `Failure` hierarchy | see `architecture.md` §8 |
| `UserId` | typed id wrapper (extension type) |

**Does not own:** anything about habits, UI or persistence.
**Depends on:** nothing.

### `design_system` (Flutter)

**Owns:** visual identity, including tokens, `ThemeData` (light and dark),
`ThemeExtension`s, motion tokens, bundled fonts, iconography and reusable
components. Full specification in `design_system.md`.

**Exports:** `AppTheme.light()/dark()`, token classes (`AppColors`,
`AppSpacing`, `AppRadii`, `AppMotion`, `AppTypography`, `AppElevation`),
`context.colors` / `context.motion` extensions, `HabitColor`,
`HabitIcon`, `AppIcons`, `AppChartTheme` (Phase 6), and every component listed in
`design_system.md` §7. That table is the single source of truth for the
component list.
**Depends on:** `flutter`, `intl` (number formats). Charts come from `fl_chart`,
which is used inside `analytics` and styled through design-system chart
tokens (`AppChartTheme`). `design_system` does not depend on `fl_chart`.

**Does not own:** domain entities. Components take primitive props.

### `app_database`: reserved

Not created until the offline phase (decision D3). It will hold the local
store schema, migrations and outbox primitives shared by feature data layers.

---

## Integrations

### `supabase_client`

**Owns:** Supabase initialization, config (URL and publishable key from
`--dart-define`), auth storage setup, and mapping exceptions to `Failure`.

**Exports:** `SupabaseConfig`, `SupabaseBootstrap.initialize()`, the
`SupabaseClient` type (re-export), `mapToFailure(Object error)`,
`Tables` (string constants for table names).
**Depends on:** `supabase_flutter`, `app_core`.

### `notifications`

**Owns:** `flutter_local_notifications` setup, permission requests,
scheduling and cancelling local reminders, and timezone setup (`timezone`
package) for scheduled notifications.

**Exports:** `LocalNotificationService` (`initialize`, `requestPermission`,
`scheduleWeekly(id, weekday, time, title, body)`, `cancel(id)`, `cancelAll`).
**Depends on:** `flutter_local_notifications`, `timezone`,
`flutter_timezone`, `app_core`.
**Used by:** only the app composition, as the adapter for habits'
`HabitReminderScheduler`.

---

## Features

### `auth`

**Responsibility:** identity and session.

| Layer | Contents |
|---|---|
| domain | `AuthUser` (id, email, displayName?, avatarUrl?), `AuthStatus` (unknown / authenticated / unauthenticated / passwordRecovery), `AuthRepository` contract; use cases `SignUpWithEmail`, `SignInWithEmail`, `SignInWithGoogle`, `SendPasswordReset`, `UpdatePassword`, `SignOut`, `WatchAuthStatus`; validators `EmailAddress`, `Password` (≥ 8 chars, letter + digit) |
| data | `SupabaseAuthDataSource`, `GoogleSignInDataSource` (wraps `google_sign_in`), `AuthRepositoryImpl` |
| presentation | `SessionCubit` (app-wide), `SignInCubit`, `SignUpCubit`, `PasswordResetCubit`; pages `SignInPage`, `SignUpPage`, `ForgotPasswordPage`, `ResetPasswordPage` |

**Exports:** `AuthModule`, `AuthUser`, `AuthStatus`, `SessionCubit`,
`SessionState`, the pages.
**Does not own:** splash and onboarding (app shell), or profile data.

### `habits`

**Responsibility:** the habit definition, meaning what the user wants to do
and when.

| Layer | Contents |
|---|---|
| domain | `Habit`, `HabitId`, `HabitName` (1–60 chars), `HabitDescription` (≤ 280), `HabitCategory` enum, `HabitColorKey`, `HabitIconKey`, `HabitSchedule` (versioned: list of `SchedulePeriod`), `Frequency` (`daily` / `weekdays(Set<Weekday>)`), `Reminder` (`LocalTimeOfDay`), `HabitDraft` (validated input); `HabitRepository`; use cases `CreateHabit`, `UpdateHabit`, `ChangeSchedule`, `ArchiveHabit`, `RestoreHabit`, `DeleteHabit`, `WatchHabits`, `GetHabit`; port `HabitReminderScheduler` |
| data | `HabitModel`, `HabitScheduleModel` (explicit `fromJson`/`toJson`), `HabitRemoteDataSource`, `HabitRepositoryImpl` (cache + stream) |
| presentation | `HabitListCubit`, `HabitEditorCubit`; pages `HabitListPage` (active / archived), `HabitEditorPage` (create and edit, multi-section form); widgets for the category, frequency and reminder sections |

**Exports:** `HabitsModule`, all domain entities and value objects,
`HabitRepository` (contract only), `HabitReminderScheduler`, the pages.
**Notes:** `isScheduledOn(LocalDate)` lives on `HabitSchedule` because
scheduling is part of the habit definition. Tracking builds on it.

### `tracking` (the main business module)

**Responsibility:** what the user actually did, and everything computed
from it.

| Layer | Contents |
|---|---|
| domain | `Completion` (habitId, date, completedAt), `CompletionRepository`; **engine:** `OccurrenceCalculator` (scheduled dates in a range), `StreakCalculator` (current and longest), `CompletionRateCalculator`, `DayProgress` (scheduled vs. done for one date), `HabitStats` value; use cases `CompleteHabit`, `UndoCompletion`, `ToggleCompletion`, `WatchCompletions(range)`, `GetHabitStats`, `GetDayProgress`; `CompletionEvent` stream |
| data | `CompletionModel`, `CompletionRemoteDataSource`, `CompletionRepositoryImpl` (month-windowed cache, optimistic writes, in-flight guard) |
| presentation | `TodayCubit`, `HabitHistoryCubit`; pages `TodayPage` (home dashboard), `HabitDetailPage` (stats, month calendar, history edits); widgets `DayStrip` (week date selector), `TodayProgressHeader` |

**Exports:** `TrackingModule`, `Completion`, the engine classes, `HabitStats`,
`DayProgress`, `CompletionEvent`, `CompletionRepository`, the pages.
**Depends on:** `habits` (public API).
**Note:** "Today" is the home dashboard. It lives here because its main job
is completing habits. Charts and trends live in `analytics`.

### `analytics`

**Responsibility:** read-only views of progress over time.

| Layer | Contents |
|---|---|
| domain | `AnalyticsRange` (week / month / year / custom), `ProgressSeries`, `HeatmapData`, `HabitPerformance`, `ConsistencyTrend`; use cases `GetOverview(range)`, `GetHeatmap(range)`, `GetHabitPerformance(range)`; all **pure functions over habits + completions**, reusing the tracking engine |
| data | none in the MVP, because analytics reads through `HabitRepository` and `CompletionRepository`. Server-side aggregation (an RPC) is added only if data volume requires it |
| presentation | `InsightsCubit`; `InsightsPage` (range switcher, overview stats, completion bar chart, trend line, heatmap, per-habit list) |

**Layout change:** no `data/` folder until it is needed.
**Depends on:** `tracking`, `habits`, `fl_chart`.

### `challenges` (designed now, built in Phase 7)

| Layer | Contents |
|---|---|
| domain | `Challenge` (template or custom: title, description, durationDays ∈ {7, 14, 21, 30} or custom 3–90), `ChallengeParticipation` (start, end, habitIds, status), `ChallengeStatus` (upcoming / active / completed / failed / abandoned), `ChallengeProgressCalculator` (uses tracking's `OccurrenceCalculator`); use cases `ListChallenges`, `JoinChallenge`, `CreateCustomChallenge`, `AbandonChallenge`, `GetChallengeProgress` |
| data | models, `ChallengeRemoteDataSource`, `ChallengeRepositoryImpl` |
| presentation | `ChallengeListCubit`, `ChallengeDetailCubit`, pages |

**Depends on:** `tracking`, `habits`.

### `achievements` (designed now, built in Phase 7)

| Layer | Contents |
|---|---|
| domain | `AchievementDefinition` (id, title, description, tier, xp, `AchievementRule`), `AchievementRule` (sealed: `TotalCompletions(n)`, `ScheduledDaysCompleted(n)`, `StreakReached(n)`, `PerfectDay`, `ActiveHabits(n)`, `ChallengeCompleted`), `ProgressSnapshot` (inputs for evaluation), `AchievementEngine.evaluate(snapshot, unlocked) → newlyUnlocked`, `XpCalculator`, `Level` (level curve); use cases `EvaluateAchievements`, `WatchUnlocked`, `GetLevel` |
| data | catalog read, `user_achievements` insert |
| presentation | `AchievementsCubit`, `AchievementsPage`, `AchievementUnlockedOverlay` |

**Depends on:** `tracking`, `habits`.

### `profile`

**Responsibility:** user-facing settings and profile data.

| Layer | Contents |
|---|---|
| domain | `Profile` (displayName, avatarUrl, timezone, weekStart), `ThemePreference` (system / light / dark), `NotificationPreferences` (remindersEnabled), `ProfileRepository`, `PreferencesRepository`; use cases `GetProfile`, `UpdateProfile`, `SetThemePreference`, `WatchThemePreference`, `DeleteAccount` (calls an RPC, see `database.md`) |
| data | `ProfileRemoteDataSource`, `PreferencesLocalDataSource` (`shared_preferences`), impls |
| presentation | `ThemeCubit` (app-wide), `ProfileCubit`; `ProfilePage`, `EditProfilePage`, `SettingsPage`, `DataManagementPage` |

**Takes callbacks:** `onSignOut`, provided by the app from `AuthModule`.

---

## App: `streaksup_app`

```
lib/
  main.dart                    # reads --dart-define, calls bootstrap
  app/
    bootstrap.dart             # error zones, Flutter error hooks, AppComposition.create, runApp
    app.dart                   # MultiBlocProvider(Session, Theme) + MaterialApp.router
    composition/
      app_composition.dart     # builds every module
      adapters/                # e.g. NotificationReminderScheduler implements HabitReminderScheduler
    launch/                    # LaunchController (splash → onboarding → ready), onboarding flag
    gallery/                   # component gallery, debug builds only
    router/
      app_router.dart          # GoRouter, listens to LaunchController (and SessionCubit from Phase 3)
      launch_redirect.dart     # pure redirect rules
      routes.dart              # path constants
    shell/
      app_shell.dart           # StatefulShellRoute scaffold + AppBottomNavigation
      fade_through_tabs.dart   # transition between tabs
      splash_page.dart
      onboarding/              # onboarding pages (app-level marketing UI, no business logic)
```

**Change from the brief:** `shell/` is added for splash, onboarding and the
tab scaffold. They are app-level concerns that belong to no feature.

### Navigation map

```
/splash
/onboarding
/gallery                       (debug builds only)
/auth/sign-in   /auth/sign-up   /auth/forgot-password   /auth/reset-password
StatefulShellRoute (bottom nav):
  /today                       (tracking.TodayPage)
     /today/habit/:habitId     (tracking.HabitDetailPage)
  /habits                      (habits.HabitListPage)
     /habits/:habitId          (tracking.HabitDetailPage, the same page as from Today)
     /habits/new               (habits.HabitEditorPage)
     /habits/:habitId/edit
  /insights                    (analytics.InsightsPage)
  /profile                     (profile.ProfilePage)
     /profile/settings  /profile/edit  /profile/data
(Phase 7: /challenges, /achievements, reached from Today and Profile)
```

Four tabs: **Today · Habits · Insights · Profile**. Challenges and
achievements are reached from Today and Profile in Phase 7 rather than
adding more tabs, which would make the bar crowded.
