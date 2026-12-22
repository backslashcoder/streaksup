# StreaksUp — Application Flows

## 1. Launch and routing

```
main() → bootstrap()
  ├─ install FlutterError.onError + PlatformDispatcher.onError (logging)
  ├─ AppComposition.create()  (Supabase init restores the persisted session)
  └─ runApp(App)
        SessionCubit starts as AuthStatus.unknown → router shows /splash
```

Router `redirect` (re-evaluated whenever `SessionCubit` changes, through
`refreshListenable`):

| Session | Onboarding seen? | Target |
|---|---|---|
| unknown | — | `/splash` |
| unauthenticated | no | `/onboarding` |
| unauthenticated | yes | `/auth/sign-in` (any `/auth/*` allowed) |
| passwordRecovery | — | `/auth/reset-password` |
| authenticated | — | `/today` (and block `/auth/*`, `/onboarding`, `/splash`) |

The splash screen stays up for at least 600 ms so the brand animation can
finish, and it never blocks on the network: session restore is local.

## 2. Onboarding (3 pages, skippable)

1. "Small habits. Bigger days." Animated ring that fills.
2. "Streaks that respect your schedule." Mon/Wed/Fri example with an
   animated streak counter.
3. "Watch consistency add up." Heatmap filling in, then the *Get started*
   CTA → sign-up (secondary: *I have an account* → sign-in).

Until Phase 3 adds accounts, *Get started* and *Skip* lead straight to
`/today`, and *I have an account* is not shown.

The onboarding-seen flag is stored locally (`shared_preferences`, read by the
app shell).

## 3. Authentication

| Flow | Steps | Errors handled |
|---|---|---|
| Sign up | email + password (inline validation) → `signUp` → if email confirmation is enabled: "Check your inbox" state; else authenticated | email taken, weak password, network |
| Sign in | email + password → authenticated → router redirects | invalid credentials (one generic message), unconfirmed email, network |
| Google | native account picker → ID token → `signInWithIdToken` | cancelled (silent), network, misconfiguration (logged) |
| Forgot password | email → `resetPasswordForEmail(redirectTo: deep link)` → confirmation state (always shown, so the screen does not reveal whether an account exists) | network |
| Reset password | deep link opens app → Supabase emits `passwordRecovery` → new password form → `updateUser` → authenticated | expired link |
| Sign out | Profile → confirm → `signOut` → composition clears repository caches → `/auth/sign-in` | none (local sign-out always succeeds) |

Deep link scheme: `io.streaksup.app://auth-callback` (added to the Supabase
redirect allow-list).

## 4. Today (home)

```
TodayPage
 ├─ Header: greeting · date · DayProgress ring (n of m done, animated)
 ├─ DayStrip: today and the 6 days before it (the edit window), tap to switch day
 ├─ List: habits scheduled on the selected day, pending first, then done
 │    HabitTile: icon/colour · name · streak chip · CompletionCheck
 └─ Empty states: no habits yet → CTA "Create your first habit";
                  nothing scheduled today → "Rest day" illustration
```

**Completion tap**, the key interaction:

1. Haptic feedback (light impact) and check animation start **immediately**.
2. `TodayCubit.toggle(habit, date)` → `ToggleCompletion` → the repository
   updates the cache optimistically → the stream emits → the ring and streak
   counter animate to the new values.
3. The remote insert runs. While it is in flight, more taps on the same
   `(habit, date)` are ignored.
4. On failure: roll back and show a snackbar ("Couldn't save. Check your
   connection." with *Retry*). The check animates back.
5. On success: a `CompletionEvent` is emitted. If the streak reaches a
   milestone (7, 14, 30, 50, 100…) or the day becomes perfect, a celebration
   plays (respecting reduced motion).

**Undo:** tap a completed check again. A snackbar also offers *Undo* for
4 s after completing.

## 5. Habit management

```
Habits tab → HabitListPage  [Active | Archived] segmented control
   ├─ tap → HabitDetailPage (stats + calendar)
   ├─ FAB / "+" → HabitEditorPage (create)
   └─ long-press → reorder mode
HabitEditorPage (one scrolling form, sticky Save):
   1. Name + description
   2. Icon picker (grid sheet) + colour swatches (live preview tile at the top)
   3. Category chips
   4. Frequency: Every day | Specific days (WeekdayPicker)
   5. Start date (default today)
   6. Reminder toggle + time (asks for notification permission the first time)
Detail overflow menu: Edit · Archive/Restore · Delete (ConfirmationDialog
   stating that history will be lost; offers Archive instead)
```

When editing a schedule, the editor explains: "Changes apply from today.
Past streaks stay as they were."

## 6. Habit detail and history

- Stat cards: current streak, longest streak, completion rate (30 days /
  all time), total.
- Month calendar: scheduled days outlined, completed days filled in the habit
  colour, missed days dimmed, extra completions shown as a small dot,
  future days disabled. Swipe between months.
- Days in the 7-day edit window can be toggled (historical edit). Older days
  are read-only, and tapping one shows a tooltip: "You can edit the last 7
  days". Stats recompute
  with animated counters.

## 7. Insights (analytics)

Range switcher **Week · Month · Year**, with an animated transition between
datasets:

1. Overview row: completion %, total completions, best streak, perfect days.
2. Bar chart: completion ratio per day (week/month) or per week (year);
   tap a bar for a tooltip.
3. Consistency trend line (rolling 7-day).
4. Heatmap (last 12 or 26 weeks, adjusted to width).
5. Per-habit performance list, sorted by rate, with trend arrows.

Empty state: fewer than 3 days of data → "Your insights will appear here
after a few days of tracking", with a preview illustration. No fake numbers.

## 8. Profile

Avatar + name, level/XP (Phase 7), then rows: Edit profile · Appearance
(System/Light/Dark, applied instantly with a crossfade) · Notifications
(global reminder switch) · Week starts on · Data management (archived
habits; **Delete account** with typed confirmation → `delete_my_account`
RPC → signed out) · Sign out · About/version.

## 9. Phase 7 flows (designed)

- **Challenges:** Today shows a "Join a challenge" card → list of templates
  (7/14/21/30) + "Create custom" → choose linked habits and start date →
  the active challenge card on Today shows a progress bar and days left →
  at the end, a completed or failed result screen.
- **Achievements:** after each `CompletionEvent`, the app runs
  `EvaluateAchievements`. New unlocks queue an `AchievementUnlockedOverlay`
  (badge reveal + XP count-up, at most one at a time). An achievements grid
  in Profile shows locked badges as silhouettes with their criteria.

## 10. Cross-cutting state handling

Every screen resolves to exactly one of **loading · empty · error · content**:

- **Loading:** skeleton shapes that match the content layout (no spinners on
  full screens). A spinner appears only inside buttons during a submit.
- **Error:** `ErrorState` with a short message and *Try again*. Errors for
  partial content show inline.
- **Content refresh:** keep the old content on screen while refreshing
  (no flash back to loading).
- Double-submit protection: buttons are disabled while their action is in
  flight.
