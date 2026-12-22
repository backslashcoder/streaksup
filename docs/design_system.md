# StreaksUp — Design System

Package: `packages/core/design_system`. **Every** colour, size, radius,
duration and curve used by feature widgets comes from here. Feature code
never contains a hex literal, a magic `EdgeInsets` value or a raw
`Duration`.

## 1. Identity

**Mood:** warm, calm and confident. Paper-like light surfaces, an ink-dark
night mode, one warm "ember" brand colour for momentum, and saffron saved for
achievement moments.

**Signature elements**

1. **The Ring**: a thick, round-capped progress ring that appears on Today,
   habit detail and the splash screen. It is the brand mark in motion.
2. **Ember-to-saffron** gradient, used *only* for streak milestones and level
   badges. Nowhere else.
3. **Tabular numerals** for every number (streaks, %, XP), so counters animate
   without jitter.
4. **Generous whitespace**, with one clear focal element per screen.

## 2. Colour tokens

All text/background pairs below were checked against WCAG 2.1
(ratio shown). Body text needs ≥ 4.5:1. Disabled text is exempt.

### Light theme

| Token | Hex | Use | Contrast |
|---|---|---|---|
| `primary` | `#C9471F` Ember 600 | buttons, links, selected nav | white on it 4.77 |
| `primaryVivid` | `#E0532B` Ember 500 | rings, progress, illustrations (non-text only) | — |
| `primaryContainer` | `#FDE6DC` | tinted chips, selected tile bg | — |
| `onPrimaryContainer` | `#6B2410` | text on container | — |
| `secondary` | `#3B3DA8` Indigo | secondary emphasis, charts series 2 | white 8.68 |
| `accent` | `#E9A21F` Saffron | XP, badges, milestone gradient end | `#1B1C26` on it 7.78 |
| `success` | `#17795A` | completed states, positive trends | on white 5.36 |
| `warning` | `#93600F` (text) / `#F2B84B` (fill) | at-risk streaks | 5.36 |
| `error` | `#C93636` | errors, destructive | on white 5.17 |
| `background` | `#FAF8F5` warm paper | scaffold | — |
| `surface` | `#FFFFFF` | cards, sheets | — |
| `surfaceElevated` | `#FFFFFF` + elevation shadow | dialogs, floating | — |
| `surfaceSunken` | `#F3F0EB` | inputs, track backgrounds | — |
| `textPrimary` | `#1B1C26` | | 15.97 on bg |
| `textSecondary` | `#5E6070` | | 5.86 on bg |
| `textDisabled` | `#8E90A0` | | exempt |
| `border` | `#E6E2DC` | | — |
| `divider` | `#EFECE7` | | — |
| `progressTrack` | `#EFEAE4` | | — |
| `progressFill` | → `primaryVivid` | | — |

### Dark theme (designed separately, not inverted)

| Token | Hex | Notes |
|---|---|---|
| `background` | `#0F1016` | blue-black ink, not pure black (avoids OLED smearing) |
| `surface` | `#171922` | |
| `surfaceElevated` | `#1F2230` | elevation is shown by **lighter surfaces + a 1 px `#FFFFFF0F` top border**, not shadows |
| `surfaceSunken` | `#12131A` | |
| `primary` | `#FF8A5C` | lighter and warmer for dark; on-primary text `#2A0E04`; 7.54 on surface |
| `primaryVivid` | `#FF7A47` | rings |
| `primaryContainer` | `#3A1E14` | |
| `secondary` | `#A9ABFF` | 8.31 on surface |
| `accent` | `#F2B84B` | 9.79 on surface |
| `success` | `#4FD1A0` | 9.14 |
| `warning` | `#F2B84B` | |
| `error` | `#FF7A7A` | 6.94 |
| `textPrimary` | `#F2F1EE` | 16.81 on bg |
| `textSecondary` | `#A6A8B6` | 7.42 on surface |
| `textDisabled` | `#5A5D6E` | exempt |
| `border` | `#2A2D3B` | |
| `divider` | `#232633` | |
| `progressTrack` | `#262938` | |

### Habit palette (`HabitColor`, whose names are the `color_key` values)

Ten curated hues, each with a light and dark variant
(`base`, `onBase`, `container`, `onContainer`): `ember`, `saffron`, `sage`, `teal`,
`ocean`, `indigo`, `violet`, `rose`, `slate`, `forest`. The
values are in `habit_color.dart` and **checked by a unit test** in both
themes: onContainer on container ≥ 4.5:1; onBase on base, and base on the
surface, ≥ 3:1.

Three more tokens serve single purposes: `bronze` and `silver` for
achievement tiers (gold is `accent`), and `shadow`/`highlight`, which make
elevation work in both themes. An unknown key falls back to `slate`.

### Implementation

```dart
@immutable
final class AppColors extends ThemeExtension<AppColors> { /* every token above */ }
// access: context.colors.textSecondary
```

`ColorScheme` is still filled in from these tokens, so stock Material
widgets (date picker, snackbar) fit in. Custom components read
`AppColors` directly.

## 3. Typography

**Families (bundled, OFL, decision D12):**

- **Plus Jakarta Sans**: display, headline, title. Geometric, warm, and
  distinctive at large sizes.
- **Inter**: body, label, caption. Very legible at small sizes on mobile.
- All numeric styles enable `FontFeature.tabularFigures()`.

| Token | Family | Size / line | Weight | Tracking |
|---|---|---|---|---|
| `displayHero` | Jakarta | 56 / 60 | 800 | −1.5 |
| `display` | Jakarta | 40 / 46 | 800 | −1.0 |
| `headlineLarge` | Jakarta | 28 / 34 | 700 | −0.5 |
| `headlineSmall` | Jakarta | 24 / 30 | 700 | −0.3 |
| `titleLarge` | Jakarta | 20 / 26 | 700 | −0.2 |
| `titleMedium` | Jakarta | 17 / 22 | 600 | −0.1 |
| `titleSmall` | Jakarta | 15 / 20 | 600 | 0 |
| `bodyLarge` | Inter | 16 / 24 | 400 | 0 |
| `bodyMedium` | Inter | 14 / 20 | 400 | 0 |
| `labelLarge` | Inter | 15 / 20 | 600 | 0.1 (buttons) |
| `labelMedium` | Inter | 13 / 16 | 600 | 0.2 (chips, tabs) |
| `caption` | Inter | 12 / 16 | 500 | 0.2 |
| `overline` | Inter | 11 / 14 | 700 | 1.0, uppercase |

Text must scale up to 200% without clipping. Layouts use `Flexible` and
wrapping, never fixed-height text boxes.

## 4. Spacing, radii, elevation

**Spacing (8-pt system)** in `AppSpacing`:

| Token | Value | | Token | Value |
|---|---|---|---|---|
| `xxs` | 4 | | `xxl` | 32 |
| `xs` | 8 | | `x3l` | 40 |
| `sm` | 12 | | `x4l` | 48 |
| `md` | 16 | | `x5l` | 64 |
| `lg` | 20 | | | |
| `xl` | 24 | | | |

Layout constants: screen horizontal padding `lg` (20), card padding `md`
(16), gap between list tiles `xs` (8), gap between sections `xxl` (32).

**Radii** in `AppRadii`: `sm 8` (chips, small badges) · `md 12` (buttons,
inputs) · `lg 16` (cards, tiles) · `xl 24` (bottom sheets, hero cards) ·
`pill`.

**Elevation (light theme only, shadows tinted with ink `#1B1C26`)**:

| Token | Shadow |
|---|---|
| `e0` | none (flat on paper, border only) |
| `e1` | 0 1 2 / 6% + 0 2 8 / 4% (cards) |
| `e2` | 0 6 20 / 8% (raised, FAB, nav bar) |
| `e3` | 0 16 40 / 12% (dialogs, sheets) |

## 5. Iconography

**✔ DECISION D14 (approved):** Use **Phosphor Icons**
(MIT) in *Regular* for UI and *Fill* for selected
states. It has a consistent, friendly stroke style that looks more premium
than stock Material Icons and covers a wide range of habit concepts
(barbell, book, drop, moon, leaf…). The names of the 55 curated
`HabitIcon` values are the `icon_key` values. The fonts are bundled in
`design_system` (decision D21). Features use `HabitIcon` and `AppIcons`,
never Material's `Icons`.

## 6. Motion system

### Tokens (`AppMotion`)

| Token | Duration | Use |
|---|---|---|
| `micro` | 100 ms | press scale, ripple-free feedback |
| `short` | 180 ms | toggles, checkbox, chip select |
| `medium` | 280 ms | state changes, nav indicator, section enter |
| `long` | 420 ms | page transitions, ring fill, chart entry |
| `celebration` | 900 ms | milestone burst, badge reveal |

| Curve | Value | Use |
|---|---|---|
| `standard` | `Cubic(0.2, 0, 0, 1)` | most transitions |
| `enter` | `Cubic(0, 0, 0, 1)` (decelerate) | elements appearing |
| `exit` | `Cubic(0.3, 0, 1, 1)` (accelerate) | elements leaving |
| `pop` | `Cubic(0.34, 1.36, 0.64, 1)` | check-in scale (about 6% overshoot, never more) |

`stagger` = 40 ms per item, **at most 6 items**; the rest appear together.

### Required motion specs

| Moment | Spec |
|---|---|
| **Habit check** | the check circle fills with the habit colour (`short`, `standard`) → the check mark draws (path trim, `short`) while the check scales 1 → 1.06 → 1. Pressing the tile itself shrinks its content to 0.97 (`micro`) A light haptic marks the tap. Undo reverses without the overshoot |
| **Progress ring** | animates its sweep from the old value to the new one (`long`, `standard`). The number in the centre uses `AnimatedCounter` |
| **Streak increase** | the counter rolls digits vertically (`medium`). At a milestone, the chip takes the ember→saffron gradient and a burst of 10 particles plays once (`CelebrationBurst`, `celebration`) |
| **Dashboard entrance** | header fades + slides 8 px (`medium`, `enter`), then list tiles stagger in |
| **Navigation** | tabs: fade-through (`medium`); push: the platform's own transition (decision D22); nav indicator pill slides between items (`medium`) |
| **Charts** | bars grow from the baseline with a stagger, lines draw left to right (`long`). Changing range crossfades and morphs values (`medium`) |
| **Badge reveal** | silhouette → scale 0.8→1 (`pop`) + one soft radial glow pulse + XP `AnimatedCounter` |
| **Level up** | full-width banner slides in, the level number rolls, and it auto-dismisses after 2.5 s |

### Rules

- **Reduced motion:** `AppMotion.of(context)` checks
  `MediaQuery.disableAnimations`. When it is set, transforms become instant,
  crossfades are capped at 150 ms, particles and shimmer are off, and
  counters jump to their final value.
- **No continuous animation** at rest (only a loading skeleton pulses): no looping pulses, breathing or
  marquees.
- **Performance:** animate only `transform` and `opacity` where possible,
  wrap animated subtrees in `RepaintBoundary`, never rebuild a whole list
  for one tile's animation, and use `AnimatedBuilder` with a `child`
  parameter. Target 60 fps on a mid-range Android device (profiled in
  Phase 8).
- `StaggeredEntrance` covers entrance and stagger effects.
  Interaction-driven animations (check, ring) use explicit
  `AnimationController`s inside the components, so the design system owns
  them.

## 7. Component library

| Component | Variants / props | States |
|---|---|---|
| `PrimaryButton` | label, icon?, `expand`, `loading` | default, pressed (0.98 scale), disabled, loading (spinner, keeps width) |
| `SecondaryButton` | outline / tonal | same |
| `AppTextButton` | inline link | |
| `AppIconButton` | standard / filled / tonal; min 48×48 hit area | |
| `AppTextField` / `AppPasswordField` | label, hint, error, obscure toggle, prefix icon | focused ring (primary, 1.5 px), error, disabled |
| `AppCard` | `flat` / `raised`, `onTap` | pressed |
| `ProgressRing` | `value`, `size`, `stroke`, `color`, `center` | animates value changes |
| `ProgressBar` | linear, rounded, animated | |
| `HabitTile` | title, subtitle, icon, colour, streak, completed, onToggle, onTap | pending / completed / disabled (future) / archived |
| `CompletionCheck` | colour, value, onChanged | animated per §6 |
| `StreakChip` | streak, `isMilestone` | none (outline flame) / active / milestone gradient |
| `CelebrationBurst` | trigger, child | off under reduced motion |
| `StaggeredEntrance` | index, child | fade only under reduced motion |
| `SectionHeader` | title, action? | |
| `AppBottomNavigation` | items, index | sliding pill indicator |
| `DayStrip` *(tracking-specific → stays in tracking)* | | |
| `CalendarMonth` / `CalendarHeatmap` | cell builder data (primitive), colours | |
| `WeekdayPicker` | selected set, `weekStart` | |
| `ColorSwatchPicker` / `IconPicker` | keys | |
| `EmptyState` | illustration, title, body, action | |
| `LoadingState` | `Skeleton` primitives (box, line, circle) with a gentle pulse that stops under reduced motion | |
| `ErrorState` | message, retry | |
| `AchievementBadge` | tier, icon, locked | locked silhouette / unlocked |
| `AnimatedCounter` | value, style, duration | digit roll |
| `ConfirmationDialog` | title, body, confirm label, `destructive` | |
| `showAppBottomSheet` | drag handle, `xl` radius, safe-area aware | |
| `showAppSnackBar` | info / success / error, action | |

`DayStrip` is listed here so nobody duplicates it, but it stays in
`tracking` because only Today uses it. A component moves to the design
system when a second feature needs it.

Text comes in as props, because `design_system` has no strings of its own.

The **component gallery** shows everything on a device: in a debug build,
open Profile → Component gallery. It can switch theme, text size and
reduced motion.

## 8. Charts (`AppChartTheme`, built with the charts in Phase 6)

Charts are drawn with `fl_chart` in `analytics`, configured *only* through
`AppChartTheme` from the design system: gridlines use `divider` (horizontal
only, dashed 4/4), axis labels use `caption` + `textSecondary`, bars have
`sm` top radii, series 1 = `primaryVivid`, series 2 = `secondary`, and
tooltips use the `surfaceElevated` card style. Heatmap intensities are 5
steps from `progressTrack` to `success`.

## 9. Accessibility

- Contrast AA as in §2. **Colour is never the only signal**: a completed
  habit also shows a check glyph, and missed days in the calendar use a
  different shape.
- Hit targets ≥ 48×48.
- Semantics: `HabitTile` reads "Read 20 pages, 5 day streak, not completed.
  Double tap to complete."
- Supports 200% text scale, screen readers and reduced motion.
- Golden tests cover light, dark and 1.5× text for the components, and each
  is also laid out on a 320 px wide screen at 200% text. After an intended
  change, run `flutter test --update-goldens` in `design_system` on Windows
  and look at the images before committing them.
