# StreaksUp — Domain Models and Use Cases

All types here are **pure Dart**: immutable, `final class`, value equality
through hand-written `==`/`hashCode` (or `equatable` if it earns its place),
and no Flutter or Supabase imports. Serialization lives in the `data/`
models, not here.

---

## 1. Shared primitives (`app_core`)

```dart
/// A calendar date with no time or time zone. DST can never shift it.
final class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day); // validated factory
  factory LocalDate.fromDateTime(DateTime local);    // takes y/m/d only
  LocalDate addDays(int n);       // via DateTime.utc arithmetic
  int daysUntil(LocalDate other); // via UTC epoch days
  Weekday get weekday;
  bool isBefore / isAfter / isAtSameDayAs;
  String toIso();                 // 'yyyy-MM-dd', matches Postgres `date`
  static LocalDate parseIso(String);
}

enum Weekday { monday, ..., sunday }  // isoNumber 1..7

abstract interface class Clock { DateTime now(); LocalDate today(); }
final class SystemClock implements Clock { ... }
final class FixedClock implements Clock { ... } // tests
```

---

## 2. Habits

### Entities and value objects

| Type | Fields / rules |
|---|---|
| `HabitId` | extension type over `String` (UUID) |
| `HabitName` | trimmed, 1–60 chars → `ValidationFailure` otherwise |
| `HabitDescription` | ≤ 280 chars, empty → null |
| `HabitCategory` | `health, fitness, learning, productivity, personalGrowth, lifestyle, custom` |
| `HabitColorKey` / `HabitIconKey` | token keys, validated against the known set with a fallback |
| `Frequency` | sealed: `Daily()` · `OnWeekdays(Set<Weekday>)` (non-empty) |
| `SchedulePeriod` | `effectiveFrom: LocalDate`, `frequency: Frequency` |
| `HabitSchedule` | non-empty list of `SchedulePeriod` ordered by `effectiveFrom`; first one == habit start date |
| `Reminder` | `LocalTimeOfDay time` (null on habit = none) |
| `Habit` | `id, name, description?, category, colorKey, iconKey, startDate, schedule, reminder?, sortOrder, archivedOn: LocalDate?, createdAt` |
| `HabitDraft` | validated input for create and edit: name, description, category, colour, icon, startDate, frequency, reminder |

### Schedule rules

```dart
Frequency frequencyOn(LocalDate d);   // period with greatest effectiveFrom <= d
bool isScheduledOn(LocalDate d) =>
    d >= startDate &&
    (archivedOn == null || d <= archivedOn) &&
    frequencyOn(d).includes(d.weekday);
```

- **Changing frequency** adds a period with `effectiveFrom = today`. If a
  period already starts today, it is replaced. Past dates keep their old
  schedule (decision D6).
- **Changing `startDate`** is allowed only to a date ≤ the earliest
  completion and earlier than the second period's `effectiveFrom` (if there
  is one). It moves the first period's `effectiveFrom` too, so completions
  are never orphaned.
- **`archivedOn`** is the device-local date of `habits.archived_at`
  (a timestamptz), converted in the data layer. The domain never sees the
  timestamp.
- `startDate` may be at most 6 days in the past (inside the edit window,
  D17) or in the future (a planned habit, not shown on Today until it
  starts). A start date further back would only create missed days that the
  user could never fill in.

### Use cases

| Use case | Behaviour |
|---|---|
| `CreateHabit(draft)` | validates → `repository.create` (one RPC writes habit + first schedule) → schedules reminder through the port |
| `UpdateHabit(id, draft)` | validates; if frequency changed → `ChangeSchedule`; reschedules reminder |
| `ChangeSchedule(id, frequency)` | upserts a period from today |
| `ArchiveHabit(id)` / `RestoreHabit(id)` | set or clear `archived_at`; cancel or restore reminder. History kept |
| `DeleteHabit(id)` | hard delete (cascades completions); UI must confirm |
| `WatchHabits({includeArchived})` | stream from the repository cache |
| `ReorderHabits(ids)` | writes `sort_order` |

---

## 3. Tracking engine (the core)

### Entities

| Type | Fields |
|---|---|
| `Completion` | `habitId, date: LocalDate, completedAt: DateTime` |
| `DayProgress` | `date, scheduled: int, completed: int, ratio` (scheduled habits only) |
| `HabitStats` | `currentStreak, longestStreak, completionRate (0..1), totalCompletions, scheduledCount, completedScheduledCount, extraCompletions` |
| `CompletionEvent` | sealed: `Completed(habitId, date)` · `Uncompleted(habitId, date)` |

### Definitions

Let **occurrences(h, today)** be the ascending list of dates `d` with
`h.isScheduledOn(d)` and `d ≤ today`. For an archived habit, the end is
`min(today, archivedOn)`.

Let **done(d)** be true if a completion exists for `(h, d)`.

1. **Pending today.** If the last occurrence is `today` and it is not done,
   it is *pending*. Pending occurrences are left out of every calculation:
   they neither extend nor break a streak and do not count against the rate.
2. **Current streak.** Starting from the most recent non-pending occurrence
   and walking backwards, count consecutive occurrences where `done(d)` is
   true. Stop at the first missed one.
3. **Longest streak.** The longest run of consecutive done occurrences in
   the list (pending excluded). This is always ≥ the current streak.
4. **Completion rate (range R).** done occurrences in R ÷ non-pending
   occurrences in R. If the denominator is 0, the rate is *undefined*
   (shown as "—"), not 0.
5. **Extra completions.** Completions on dates that are not occurrences
   (allowed by the DB; they can exist after a schedule change). They are
   counted in `totalCompletions` and ignored by streaks and rates.
6. **Future dates.** `CompleteHabit` rejects `date > clock.today()` and
   `date < startDate` with `ValidationFailure`. Completing an archived habit
   is rejected.
7. **Edit window (D17).** Completions can be added or undone only for dates
   in `[max(startDate, today − 6), today]`, which is today plus the 6 days
   before it. Anything older is read-only, and both `CompleteHabit` and
   `UndoCompletion` reject it with `ValidationFailure`. The rule lives in one
   place, `EditWindow.contains(date, today)`, so changing N later is a
   one-line change. Stats are recomputed from source records, so edits are
   always consistent.

   The engine itself (rules 1–5) has **no** window: it computes over whatever
   completions exist. The window limits only *writes*, so tests can build
   any history.

### Worked examples (each becomes a unit test)

| # | Schedule | Completions | Today | Current | Longest |
|---|---|---|---|---|---|
| 1 | Mon/Wed/Fri from Mon 1 Jun | Mon 1, Wed 3, Fri 5 | Sat 6 | **3** | 3 |
| 2 | same | Mon 1, Wed 3, Fri 5 | Mon 8 (not done yet) | **3** (today pending) | 3 |
| 3 | same | Mon 1, Wed 3, Fri 5 | Tue 9 (Mon 8 missed) | **0** | 3 |
| 4 | Daily | every day 1–10 except 5 | 10 (done) | 5 | 5 (6–10); 1–4 = 4 |
| 5 | Daily → Mon/Wed/Fri from Wed 10 | daily 1–9, then Wed 10, Fri 12 | Sat 13 | **11** | 11 |
| 6 | Mon/Wed/Fri | extra on Tue 2 | — | Tue ignored by streaks, counted as an extra |
| 7 | Daily, start date = today | none | today | 0, rate undefined |
| 8 | Daily, archived on 10th | 1–10 | 20th | 10 (frozen) | 10 |
| 9 | Daily across a DST change (EU 29 Mar) | 28, 29, 30 | 30 | 3 (LocalDate is DST-safe) | 3 |

### Engine API

```dart
final class OccurrenceCalculator {
  const OccurrenceCalculator();
  Iterable<LocalDate> occurrences(Habit h, {required LocalDate from, required LocalDate to});
}

final class StreakCalculator {
  const StreakCalculator(this._occurrences);
  StreakResult calculate(Habit h, Set<LocalDate> completedDates, {required LocalDate today});
}

final class HabitStatsCalculator { HabitStats calculate(...); }
final class DayProgressCalculator {
  DayProgress forDate(LocalDate d, List<Habit> habits, Map<HabitId, Set<LocalDate>> completions);
}
```

**Complexity:** O(days since start) per habit, which is about 3,650
iterations for 10 years. Cubits compute this outside `build` and cache it
per data change. If profiling shows a problem, this is easy to move into an
isolate later.

### Use cases

| Use case | Behaviour |
|---|---|
| `ToggleCompletion(habit, date)` | rule checks (§3.6) → complete or undo; optimistic; emits `CompletionEvent` |
| `CompleteHabit` / `UndoCompletion` | explicit variants used by history edits |
| `WatchCompletions(range)` | stream from the month-windowed cache |
| `GetHabitStats(habit)` | loads the full history for one habit → `HabitStats` |
| `GetDayProgress(date)` | Today header ring |

---

## 4. Analytics

Pure functions over `List<Habit>` + completions, reusing the tracking
engine.

| Output | Definition |
|---|---|
| `Overview(range)` | overall rate, total completions, best current streak, perfect days |
| `ProgressSeries(range, granularity)` | per day (week/month) or per week (year): done ÷ scheduled |
| `HeatmapData(range)` | per date: intensity 0–4 from `DayProgress.ratio` (0, ≤ .25, ≤ .5, ≤ .75, ≤ 1); unscheduled = empty cell |
| `HabitPerformance(range)` | per habit: rate, current/longest streak, trend vs. previous equal range |
| `ConsistencyTrend` | rolling 7-day rate across the range |

---

## 5. Achievements and XP (Phase 7)

```dart
sealed class AchievementRule {}
final class TotalCompletions extends AchievementRule { final int n; }
final class ScheduledDaysCompleted extends AchievementRule { final int n; } // distinct dates with ≥1 scheduled completion
final class StreakReached extends AchievementRule { final int n; }          // any habit's longest streak ≥ n
final class PerfectDay extends AchievementRule {}                           // a past-or-today date where all scheduled habits are done (≥1)
final class ActiveHabits extends AchievementRule { final int n; }           // non-archived habits ≥ n
final class ChallengeCompleted extends AchievementRule { final int n; }

final class ProgressSnapshot { totalCompletions, scheduledDaysCompleted, bestStreak, perfectDays, activeHabits, challengesCompleted }

final class AchievementEngine {
  List<AchievementDefinition> newlyUnlocked(
      ProgressSnapshot s, List<AchievementDefinition> catalog, Set<String> unlockedIds);
}
```

- **Unlocks are permanent.** Undoing a completion never removes a badge.
- **XP** = 10 × total completions + Σ unlocked achievement XP. It is derived,
  so undoing a completion removes its 10 XP.
- **Level**: the XP needed to reach level L is `50 · L · (L − 1)`
  (L1 = 0, L2 = 100, L3 = 300, L4 = 600, L5 = 1000, …).
  `Level.fromXp(xp)` gives the current level and the progress toward the
  next one.

## 6. Challenges (Phase 7)

| Type | Rules |
|---|---|
| `Challenge` | template (`ownerId == null`) or custom; `durationDays` 3–90 |
| `ChallengeParticipation` | `startDate`, `endDate = start + duration − 1`, `habitIds` (≥ 1), `status` |
| `ChallengeProgress` | over `[start, min(end, today)]`: done ÷ scheduled occurrences of the linked habits (pending today excluded); `daysRemaining` |
| Finish rule | after `end_date`: **completed** if rate ≥ 80%, otherwise **failed**. `abandoned` is set by the user. The 7-day edit window (D17) also means a result is final 7 days after `end_date` at the latest |

✔ Success threshold: **80%** (approved), in line with "consistency over
perfection". It is a single domain constant,
`ChallengeRules.successThreshold`.

## 7. Auth and profile

| Type | Rules |
|---|---|
| `EmailAddress` | trimmed, lowercase, basic RFC-lite regex |
| `Password` | ≥ 8 chars, at least 1 letter and 1 digit (sign-up only; sign-in accepts any non-empty value) |
| `AuthUser` | `id: UserId, email, displayName?, avatarUrl?` |
| `AuthStatus` | `unknown` (splash) · `authenticated(user)` · `unauthenticated` · `passwordRecovery` |
| `Profile` | `displayName? (1–40), avatarUrl?, timezone, weekStart: Weekday` |
| `ThemePreference` | `system` · `light` · `dark` (stored locally) |
