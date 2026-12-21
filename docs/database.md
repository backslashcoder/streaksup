# StreaksUp — Database Design (Supabase PostgreSQL)

Status: **Phase 0 design.** No migration has been written yet. The DDL
below is the reviewed target, and it is split into migrations as listed in
§8.

## 1. Principles

1. **Source records are the truth.** Completions and schedules are stored.
   Streaks, rates and XP are **derived**, either in the Dart domain or in
   views. No stored counters in the MVP.
2. **Every private row has a `user_id`**, defaulting to `auth.uid()`, and is
   protected by RLS policies for the `authenticated` role only.
3. **Ownership consistency is enforced by the database.** Child rows use a
   composite foreign key `(habit_id, user_id) → habits(id, user_id)`, so a
   completion can never point at someone else's habit, even if client code
   is wrong.
4. **Dates vs. timestamps.** Calendar facts use `date` (the user's local
   civil date). Audit facts use `timestamptz`.
5. **Archiving is not deleting.** `archived_at` hides a habit but keeps all
   history. Hard delete is an explicit, confirmed user action that cascades.
6. **Every schema change is a migration** in `supabase/migrations/`. The
   dashboard is never used to change the schema.

## 2. Entity relationship overview

```
auth.users 1─1 profiles 1─* habits 1─* habit_schedules
                   │            │
                   │            └─1─* habit_completions
                   │
                   ├─* challenge_participants *─1 challenges (template | owned)
                   │          └─* challenge_participant_habits *─1 habits
                   │
                   └─* user_achievements *─1 achievements (catalog)

user_statistics = VIEW over habits + habit_completions + user_achievements
```

## 3. Tables

### 3.1 `profiles`

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK, FK → `auth.users(id)` ON DELETE CASCADE |
| display_name | text | null, length 1–40 |
| avatar_url | text | null |
| timezone | text | not null, default `'UTC'` (IANA name, set by the client after sign-in) |
| week_start | smallint | not null default 1, check 1–7 (ISO: 1 = Monday) |
| created_at / updated_at | timestamptz | not null default now() |

Created automatically by a trigger on `auth.users` insert.

### 3.2 `habits`

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK default `gen_random_uuid()` |
| user_id | uuid | not null default `auth.uid()`, FK → profiles ON DELETE CASCADE |
| name | text | not null, trimmed length 1–60 |
| description | text | null, length ≤ 280 |
| category | text | not null, check in (`health`,`fitness`,`learning`,`productivity`,`personal_growth`,`lifestyle`,`custom`) |
| color_key | text | not null (design token key, decision D8) |
| icon_key | text | not null (icon token key) |
| start_date | date | not null |
| reminder_time | time | null (local wall-clock time; null = no reminder) |
| sort_order | integer | not null default 0 |
| archived_at | timestamptz | null |
| created_at / updated_at | timestamptz | not null default now() |

Unique `(id, user_id)` exists to support composite FKs.
Partial index `(user_id, sort_order) where archived_at is null`.

`category` and `color_key` use `text + check` rather than Postgres enums,
because enum changes are awkward to migrate. Unknown `color_key` or
`icon_key` values fall back to defaults in the client.

### 3.3 `habit_schedules` (versioned, decision D6)

A habit has one or more schedule periods. The schedule in effect on date
`d` is the row with the greatest `effective_from ≤ d`. The first row's
`effective_from` equals the habit's `start_date`.

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK |
| habit_id | uuid | not null |
| user_id | uuid | not null default `auth.uid()` |
| effective_from | date | not null |
| frequency | text | not null, check in (`daily`,`weekdays`) |
| weekdays | smallint[] | null if `daily`; otherwise a non-empty subset of {1..7} |
| created_at | timestamptz | not null default now() |

- Unique `(habit_id, effective_from)`: editing a schedule twice on the same
  day **replaces** that day's row (upsert).
- FK `(habit_id, user_id) → habits(id, user_id)` ON DELETE CASCADE.

### 3.4 `habit_completions`

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK |
| habit_id | uuid | not null |
| user_id | uuid | not null default `auth.uid()` |
| completed_on | date | not null (user's local date) |
| completed_at | timestamptz | not null default now() (audit) |

- **Unique `(habit_id, completed_on)`**: no duplicate completions.
- FK `(habit_id, user_id) → habits(id, user_id)` ON DELETE CASCADE.
- Index `(user_id, completed_on)` for range queries (Today, calendar,
  analytics).
- Trigger `validate_completion` rejects:
  - `completed_on < habit.start_date`
  - `completed_on > (now() at time zone 'utc')::date + 1`. The +1 day of
    slack is for users in UTC+ zones. The exact "not in the future" rule is
    enforced in the domain using the device's local date.
  - `completed_on < (now() at time zone 'utc')::date - 7`. This is the
    server-side guard for the 7-day edit window (D17), with one day of slack
    for time zones. The exact window is enforced in the domain.
  - completions for an archived habit
- Undo is a `DELETE` of the row. Completions have no soft-delete. A
  `before delete` trigger applies the same `- 7` day guard, so old history
  cannot be removed one completion at a time. Deleting the whole habit still
  cascades.

### 3.5 `challenges`

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK |
| owner_id | uuid | **null = built-in template**; otherwise FK → profiles ON DELETE CASCADE |
| title | text | not null, length 1–60 |
| description | text | null, length ≤ 500 |
| duration_days | integer | not null, check 3–90 (templates use 7/14/21/30) |
| created_at | timestamptz | not null default now() |

### 3.6 `challenge_participants`

| Column | Type | Constraints |
|---|---|---|
| id | uuid | PK |
| challenge_id | uuid | not null FK → challenges ON DELETE CASCADE |
| user_id | uuid | not null default `auth.uid()` FK → profiles ON DELETE CASCADE |
| start_date | date | not null |
| end_date | date | not null, check `end_date >= start_date`. A **snapshot** of start + duration − 1, so later edits to a custom challenge do not change a run that has already started (justified redundancy) |
| status | text | not null default `active`, check in (`active`,`completed`,`failed`,`abandoned`) |
| finished_at | timestamptz | null |
| created_at | timestamptz | not null default now() |

Unique `(id, user_id)`; unique `(user_id, challenge_id, start_date)`.
"Upcoming" is derived (`start_date > today`), not stored. A terminal status
is written when the client evaluates a finished run.

### 3.7 `challenge_participant_habits`

| Column | Type | Constraints |
|---|---|---|
| participant_id | uuid | PK part |
| habit_id | uuid | PK part |
| user_id | uuid | not null default `auth.uid()` |

FKs `(participant_id, user_id) → challenge_participants(id, user_id)` and
`(habit_id, user_id) → habits(id, user_id)`, both ON DELETE CASCADE.

### 3.8 `achievements` (catalog, read-only to clients)

| Column | Type | Constraints |
|---|---|---|
| id | text | PK, e.g. `first_step` |
| title | text | not null |
| description | text | not null |
| tier | text | check in (`bronze`,`silver`,`gold`) |
| xp | integer | not null, check ≥ 0 |
| rule | text | not null, e.g. `total_completions`, `streak_reached`, `perfect_day`, `active_habits`, `scheduled_days_completed`, `challenge_completed` |
| threshold | integer | not null default 1 |
| sort_order | integer | not null default 0 |

The Dart domain maps `rule` to a sealed `AchievementRule`. **Unknown rules
are ignored**, so the catalog can grow without breaking older app builds.
Seeded by migration:

| id | rule | threshold | xp |
|---|---|---|---|
| first_step | total_completions | 1 | 10 |
| getting_started | scheduled_days_completed | 3 | 25 |
| one_week_strong | streak_reached | 7 | 50 |
| consistency_king | total_completions | 30 | 100 |
| perfect_day | perfect_day | 1 | 30 |
| habit_master | active_habits | 5 | 75 |

### 3.9 `user_achievements`

| Column | Type | Constraints |
|---|---|---|
| user_id | uuid | default `auth.uid()`, FK → profiles ON DELETE CASCADE |
| achievement_id | text | FK → achievements |
| unlocked_at | timestamptz | not null default now() |

PK `(user_id, achievement_id)`, so an achievement unlocks only once. Clients
may insert and select their own rows. No update or delete.

### 3.10 `user_statistics` (VIEW, decision D9)

```sql
create view public.user_statistics with (security_invoker = true) as
select p.id as user_id,
       (select count(*) from habits h where h.user_id = p.id and h.archived_at is null) as active_habits,
       (select count(*) from habit_completions c where c.user_id = p.id) as total_completions,
       (select coalesce(sum(a.xp), 0) from user_achievements ua
          join achievements a on a.id = ua.achievement_id where ua.user_id = p.id) as achievement_xp
from profiles p;
```

`security_invoker = true` makes RLS from the base tables apply. XP and level
are computed in Dart: `xp = 10 × total_completions + achievement_xp`, and
the level curve is in `domain_models.md`. If this view becomes slow, we can
change it to a trigger-maintained table without changing any client code.

## 4. Row Level Security

RLS is **enabled on every table** in `public`. Policies apply to role
`authenticated` only, and `anon` gets nothing. `auth.uid()` is wrapped as
`(select auth.uid())` so Postgres evaluates it once per query.

| Table | select | insert | update | delete |
|---|---|---|---|---|
| profiles | own (`id = uid`) | trigger only | own | (via account deletion) |
| habits | own | `user_id = uid` | own (both `using` and `with check`) | own |
| habit_schedules | own | own | own | own |
| habit_completions | own | own | — (immutable; undo = delete) | own |
| challenges | `owner_id is null or owner_id = uid` | `owner_id = uid` | own | own |
| challenge_participants | own | own | own | own |
| challenge_participant_habits | own | own | — | own |
| achievements | all authenticated | — | — | — |
| user_achievements | own | own | — | — |

Composite FKs (§1.3) and `with check` clauses together prevent writing rows
that point at another user's data. RLS is tested with pgTAP in
`supabase/tests/rls.test.sql`, with two users and cross-access attempts on
every table.

## 5. Functions and triggers

| Name | Kind | Purpose |
|---|---|---|
| `handle_new_user()` | trigger on `auth.users` after insert, `security definer`, `set search_path = ''` | insert `profiles` row (display name from OAuth metadata if present) |
| `set_updated_at()` | before update trigger | maintain `updated_at` |
| `validate_completion()` | before insert trigger on `habit_completions` | rules in §3.4 |
| `delete_my_account()` | RPC, `security definer`, `set search_path = ''`, executable only by `authenticated` | `delete from auth.users where id = auth.uid()`; everything cascades |
| `create_habit(...)` | RPC, `security invoker` | inserts the habit **and** its first schedule in one transaction, so a habit without a schedule can never exist |

## 6. Reference DDL (core tables)

```sql
create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) between 1 and 40),
  avatar_url   text,
  timezone     text not null default 'UTC',
  week_start   smallint not null default 1 check (week_start between 1 and 7),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.habits (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name          text not null check (char_length(btrim(name)) between 1 and 60),
  description   text check (char_length(description) <= 280),
  category      text not null check (category in
                  ('health','fitness','learning','productivity','personal_growth','lifestyle','custom')),
  color_key     text not null,
  icon_key      text not null,
  start_date    date not null,
  reminder_time time,
  sort_order    integer not null default 0,
  archived_at   timestamptz,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (id, user_id)
);
create index habits_user_active_idx on public.habits (user_id, sort_order) where archived_at is null;

create table public.habit_schedules (
  id             uuid primary key default gen_random_uuid(),
  habit_id       uuid not null,
  user_id        uuid not null default auth.uid(),
  effective_from date not null,
  frequency      text not null check (frequency in ('daily','weekdays')),
  weekdays       smallint[],
  created_at     timestamptz not null default now(),
  unique (habit_id, effective_from),
  foreign key (habit_id, user_id) references public.habits (id, user_id) on delete cascade,
  check (
    (frequency = 'daily' and weekdays is null) or
    (frequency = 'weekdays' and cardinality(weekdays) between 1 and 7
       and weekdays <@ array[1,2,3,4,5,6,7]::smallint[])
  )
);

create table public.habit_completions (
  id           uuid primary key default gen_random_uuid(),
  habit_id     uuid not null,
  user_id      uuid not null default auth.uid(),
  completed_on date not null,
  completed_at timestamptz not null default now(),
  unique (habit_id, completed_on),
  foreign key (habit_id, user_id) references public.habits (id, user_id) on delete cascade
);
create index habit_completions_user_date_idx on public.habit_completions (user_id, completed_on);

alter table public.habit_completions enable row level security;
create policy "completions_select_own" on public.habit_completions
  for select to authenticated using (user_id = (select auth.uid()));
create policy "completions_insert_own" on public.habit_completions
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "completions_delete_own" on public.habit_completions
  for delete to authenticated using (user_id = (select auth.uid()));
-- same pattern for every other private table
```

## 7. Planned evolution (not in the MVP)

| Need | Change |
|---|---|
| Quantity habits | `habits.target_count int default 1`, `habit_completions.count int default 1`. The unique key stays the same |
| "N times per week" | new `frequency = 'times_per_week'` + `times_per_week smallint` on `habit_schedules` |
| Offline outbox | client-generated UUIDs are **already** possible (`id` accepts client values), so later offline inserts can be idempotent |
| Server-side reminders | uses `profiles.timezone` + `habits.reminder_time` |

## 8. Migration plan

| Migration | Phase |
|---|---|
| `…_profiles.sql`: profiles, `handle_new_user`, `set_updated_at`, RLS | 3 |
| `…_habits.sql`: habits, habit_schedules, `create_habit` RPC, RLS | 4 |
| `…_completions.sql`: habit_completions, `validate_completion`, RLS | 5 |
| `…_account_deletion.sql`: `delete_my_account` | 6 (profile data management) |
| `…_gamification.sql`: achievements (+ seed), user_achievements, challenges, participants, `user_statistics` view | 7 |

`supabase/seed.sql` holds **local development data only** (a demo user and
habits). It is never applied to production. The catalog seed for
achievements lives in a migration because production needs it.
