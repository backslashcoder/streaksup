# StreaksUp — Design System

Package: `packages/core/design_system`. The product owner's **Figma Make
design** is the source of truth (decision D24). This file describes how it is
built here. Feature code never contains a hex value.

## 1. Breakpoints (`Breakpoint`)

| Name | From | What changes |
|---|---|---|
| | 0 | one column, bottom bar, dialogs fill the screen |
| `sm` | 640 | dialogs are cards; more columns |
| `md` | 768 | an icon rail of 76 px replaces the bottom bar |
| `lg` | 1024 | sidebar of 210 px with labels; the date in the header |
| `xl` | 1280 | sidebar of 238 px; the widest layout |

The content is at most 1500 px wide. Ask with `context.isAtLeast(...)`.

## 2. Colour

`AppColors` changes with the theme (`context.colors`):

| Token | Light | Dark | Use |
|---|---|---|---|
| `paper` | `#F8F7FB` | `#171320` | the page |
| `panel` | `#FFFFFF` | `#221C2E` | cards, sidebar, header, controls |
| `ink` | `#221B34` | `#F5EFFF` | text |
| `muted` | `#665E76` | `#C0B4D0` | secondary text |
| `line` | `#EBE8F0` | `#3B314B` | borders |
| `soft` | `#F0EBFB` | `#342647` | selected and hovered items, tracks |
| `accent` | `#623BBB` | `#CCB4FF` | links, icons, the current page |

`AppPalette` holds the colours that are the same in both themes, such as
`brand` `#6037B6`, the hero, the bars and the heatmap. `AppTone` holds the
five pastel pairs of the icon tiles: violet, mint, coral, blue and gold.

A unit test keeps every text pair at 4.5:1 or better.

## 3. Type

**Manrope** 800 for headings and large figures, **Inter** for everything else.
Both are bundled (OFL). `AppTypography` has the styles. The base size is 14/20.

Use **`AppText`** for a style with letter spacing or a line height that is not
a whole number, and `Text` for the rest. `AppText` lays text out as a browser
does (D27).

## 4. Boxes and pixels

`Box` is a CSS-like box: border inside, chosen sides, shadows, and edges on
whole pixels. `PixelSnap` does the same for drawings. Beware of `Opacity`: it
makes a layer, even at 1, and breaks the snapping of what is inside.

## 5. Icons

`AppIcons` holds the SVG paths of the design, drawn with a 1.7 stroke on a
24 px grid. Add an icon by adding its path. Features never use Material's
`Icons`.

## 6. Components

| Group | Components |
|---|---|
| Buttons | `PrimaryButton`, `GhostButton`, `GhostButton.icon`; `Tappable` for anything else that is pressed |
| Layout | `PageHeader`, `Panel`, `Section`, `ResponsiveGrid`, `StatCard` |
| Small parts | `IconTile`, `Dot`, `PillLabel`, `Meter`, `EmptyText`, `Avatar`, `Brand`, `BrandMark` |
| Forms | `Field`, `AppTextField`, `AppSelect`, `AppCheckbox`, `PickerControl`, `SegmentedToggle`, `Disclosure` |
| Overlays | `showAppDialog`, `ToastHost` and `showToast` |

Form controls look like the browser's own, as in the design. Components take
text as props and know nothing about habits. A component moves here when a
second feature needs it.

## 7. Motion

Hover colours fade in 150 ms and pressed buttons shrink to 98%. Bars, rings
and meters move to a new value. Pages change at once. Take every duration from
`context.motion(...)`: it is zero when the user asks for reduced motion.

## 8. Accessibility

- Everything that can be pressed is a `Tappable`: it works with the keyboard,
  shows a focus ring and has a role and a label.
- Hit targets are 44 px high.
- Colour is never the only signal.

## 9. Tests

`flutter test` in the package covers behaviour, contrast and pictures of the
components in both themes. The pictures are made on Windows and only match
there (D23). After an intended change, run `flutter test --update-goldens` on
Windows and look at them before committing.
