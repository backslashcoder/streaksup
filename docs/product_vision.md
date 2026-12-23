# StreaksUp — Product Vision

> **Small habits. Bigger days.**

## 1. What StreaksUp is

StreaksUp is a habit-building app for people who want steadier routines in
health, fitness, learning, productivity and personal growth. It helps them
come back every day through clear daily focus, honest streaks, meaningful
progress visuals and light gamification.

## 2. Who it is for

| Persona | Need | What StreaksUp gives them |
|---|---|---|
| **The restarter**: has tried habit apps and quit | Low friction, no guilt | A calm Today screen, one-tap completion, streaks that respect their schedule |
| **The optimiser**: tracks fitness or study routines | Real data | Per-habit performance, heatmaps, consistency trends |
| **The motivated-by-games** user | Rewards that feel earned | XP, levels, achievements and time-boxed challenges |

## 3. Product principles

1. **Consistency over perfection.** Streaks count *scheduled occurrences*.
   A Mon/Wed/Fri habit is never "broken" by a Tuesday.
2. **Simplicity over feature overload.** Every screen has one main job.
3. **Visual feedback over notifications.** Progress shows up in the
   interface: rings fill, numbers count up, badges appear. Reminders are
   opt-in and per habit.
4. **Meaningful gamification.** XP and achievements reward real behaviour
   only. Nothing is paid, random or manipulative.
5. **Experience over shortcuts.** Loading, empty and error states get the
   same design care as the main flows.

## 4. Core experience loop

```
Open app → Today shows what is due → tap to complete →
instant feedback (check, ring fills, streak ticks up) →
milestone? → celebration → come back tomorrow
```

The key moment is the **completion tap**. It must feel instant, satisfying
and reliable, with optimistic UI and no duplicate submissions.

## 5. MVP scope (first usable release)

1. Authentication (email/password, Google, password reset, session persistence)
2. Habit creation
3. Habit editing and archiving
4. Daily habit tracking with undo
5. Accurate schedule-aware streaks
6. Today dashboard
7. Monthly completion calendar
8. Basic analytics
9. Light and dark themes
10. Purposeful animation and micro-interactions
11. Supabase persistence
12. Secure per-user data access (RLS)

**Designed now, built later:** challenges, achievements, XP and levels,
reminders, offline queueing.

## 6. Non-goals (for now)

- Social feeds, friends or leaderboards
- Paid tiers or ads
- Quantity habits ("drink 8 glasses"). The first release has yes/no habits
  only; the schema leaves room to add quantities later (see `database.md` §7)
- A full offline sync engine
- Native app stores as the first target. StreaksUp is a responsive web app;
  Android and iOS builds stay possible

## 7. Success signals

- Day-7 and day-30 retention
- Share of active users completing at least one habit per scheduled day
- Median time from app open to first completion (target: under 3 s)
- Crash-free sessions ≥ 99.5%
