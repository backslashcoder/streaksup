# StreaksUp — Application Flows

## 1. Launch and routing

```
main() → bootstrap()
  ├─ install FlutterError.onError + PlatformDispatcher.onError (logging)
  ├─ AppComposition.create()  (Supabase init restores the persisted session)
  └─ runApp(App)
```

The browser's address decides the first page. Phase 3 adds `SessionCubit` and
sends signed-out users to `/auth/sign-in`; until then everything is open.

## 2. Onboarding

None: the design has no splash or onboarding screens.

## 3. Authentication

The screens exist as a preview that says no account is created. Phase 3 makes
them work as follows.

| Flow | Steps | Errors handled |
|---|---|---|
| Sign up | email + password (inline validation) → `signUp` → if email confirmation is enabled: "Check your inbox" state; else authenticated | email taken, weak password, network |
| Sign in | email + password → authenticated → router redirects | invalid credentials (one generic message), unconfirmed email, network |
| Google | to be settled in Phase 3 (D11) | cancelled (silent), network, misconfiguration (logged) |
| Forgot password | email → `resetPasswordForEmail(redirectTo: deep link)` → confirmation state (always shown, so the screen does not reveal whether an account exists) | network |
| Reset password | deep link opens app → Supabase emits `passwordRecovery` → new password form → `updateUser` → authenticated | expired link |
| Sign out | Profile → confirm → `signOut` → composition clears repository caches → `/auth/sign-in` | none (local sign-out always succeeds) |

Deep link scheme: `io.streaksup.app://auth-callback` (added to the Supabase
redirect allow-list).

## 4. Overview (home)

Greeting and date · today's progress · three figures · today's habits · weekly
chart · upcoming reminders · recent achievements.

**Completing a habit:** tap its check. The repository changes, its stream
updates `TrackingCubit`, and every figure on the page follows. A toast
confirms it, and tapping again takes it back. From Phase 5 the change is
optimistic: a failed write rolls back and says so.

## 5. Habit management

`/habits` lists active or archived habits, with a search and a category filter
that survive a visit to another page. *New habit* and *Edit habit* open the
editor: a dialog, or the full screen on a phone. It asks for name, description,
category, frequency (daily, weekdays, custom), start date, reminder, icon and
colour. *Save* is disabled until there is a name. Archiving keeps the history.

## 6. Habit details and calendar

Streaks, completion over 30 days, weekly chart and a month calendar. Choosing
a day shows its habits. Only today and the six days before it can be changed
(D17); older days are read-only.

## 7. Analytics

Six figures, the weekly chart with a choice of three weeks, a 28-day heatmap
and the figures per habit.

## 8. Settings

Name and email, theme (applied at once and saved), in-app reminders, links to
challenges and achievements, what happens to the data, and the auth preview.

## 9. Challenges and achievements

- **Challenges** count days with at least one completion, for some of them only
  in one category. A challenge is open, active, completed or expired; an
  expired one can be retried.
- **Achievements** unlock at a number of completions or a longest streak. Each
  completion gives 10 XP, and a level takes 500.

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
