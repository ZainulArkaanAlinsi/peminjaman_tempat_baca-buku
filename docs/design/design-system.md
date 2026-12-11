# Design system: Editorial Library

Shared design language for both clients: the Flutter app (`lib/`) and the React/Inertia website and
PWA (`backend/resources/js`). Each client implements these tokens in its own code; names should
match so a screen can be compared side by side.

Direction: a premium editorial library. Warm paper, deep forest green, generous book covers,
serif headlines used sparingly, calm iOS-grade interaction. Not a generic admin template and not a
stock Cupertino or Material look.

Replaces the iOS system-grey look of December 2026 (`#F2F2F7` backgrounds, SF Pro on web).

## Colour tokens

Contrast ratios are measured (WCAG 2.x) against the background they are used on.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `bg` | `#F6F4ED` warm ivory | `#0F1411` | Screen background |
| `surface` | `#FFFFFF` | `#171D19` | Cards, sheets, fields |
| `surface-2` | `#DCE7DD` muted sage | `#1F2822` | Tinted panels, selected chips, quick actions |
| `primary` | `#193F2D` forest green | `#8FC2A5` | Primary buttons, active states, links |
| `on-primary` | `#FFFFFF` (11.7:1) | `#0E1A13` (8.9:1) | Text on `primary` |
| `ink` | `#202820` (13.8:1 on bg) | `#ECEFE9` (16:1) | Primary text |
| `muted` | `#5E665E` (5.4:1 on bg) | `#A3ACA4` (8:1) | Secondary text, meta |
| `sage` | `#78917C` (3.1:1) | `#78917C` | Icons, dividers, decorative only. Not for body text |
| `amber` | `#BD8B45` (2.8:1) | `#D9A85E` | Stars, highlights. Graphic use only in light mode |
| `amber-text` | `#8A5E1F` (5.2:1) | `#D9A85E` (7.9:1) | Amber text such as ratings |
| `separator` | `rgba(32,40,32,0.12)` | `rgba(236,239,233,0.12)` | Hairlines |
| `success` | `#2F7A4F` | `#7FD3A0` | Available, returned |
| `warning` | `#8A5E1F` | `#D9A85E` | Due soon, pending |
| `danger` | `#B3261E` | `#FF8A80` | Overdue, errors, destructive |

`#777F77` from the original brief fails AA on ivory (3.75:1) and was darkened to `#5E665E`.
Status is never shown by colour alone: pair it with an icon or a label.

## Typography

- **Fraunces** (variable, OFL): screen titles, hero book titles, book detail title, section titles,
  generated covers. Weight 600, optical size high. Never for buttons, form labels, nav or body text.
- **Instrument Sans** (variable, OFL): all interface text.
- Numbers that change (counts, dates, stock) use tabular figures.

| Role | Font | Size / line | Weight |
| --- | --- | --- | --- |
| Display (home hero title) | Fraunces | 30 / 36 | 600 |
| Title 1 (screen title) | Fraunces | 28 / 34 | 600 |
| Title 2 (section title) | Fraunces | 21 / 26 | 600 |
| Title 3 (card title) | Instrument Sans | 17 / 22 | 600 |
| Body | Instrument Sans | 15 / 22 | 400 |
| Callout | Instrument Sans | 14 / 20 | 500 |
| Label (buttons, chips) | Instrument Sans | 14 / 18 | 600 |
| Caption | Instrument Sans | 12 / 16 | 500 |
| Overline | Instrument Sans | 11 / 14, +0.08em, uppercase | 600 |

Text must reflow with system text scaling up to 1.3x without clipping.

## Spacing, radius, elevation

- 4 pt grid: 4, 8, 12, 16, 20, 24, 32, 40, 56.
- Mobile screen margin 20; card padding 16; gap between sections 32.
- Radius: `sm` 8, `md` 12, `lg` 16, `xl` 24, `pill` 999. Book covers 6 (paper, not app tiles).
- Elevation (light only; dark uses lighter surfaces instead of shadows):
  - `shadow-card`: `0 1px 2px rgba(25,63,45,0.06), 0 8px 24px rgba(25,63,45,0.08)`
  - `shadow-cover`: `0 2px 4px rgba(25,40,32,0.12), 0 12px 28px rgba(25,40,32,0.18)`; covers also get a
    3 px darker spine strip on the left edge.
- No thick borders. Hairline `separator` only where grouping needs it.

## Book covers

- Aspect ratio 2:3 everywhere. Real cover image when present, otherwise the generated cover.
- Minimum widths: shelf 112 (phone), grid card fills its column, hero 132 to 160, detail 168 to 200.

## Layout and breakpoints

| Width | Catalogue layout |
| --- | --- |
| < 360 | List rows (cover 64 wide + text) |
| 360 to 599 | 2-column grid |
| 600 to 1023 | 3 to 4 columns |
| >= 1024 | Desktop layout (web), sidebar filters |

- Bottom navigation (mobile): 4 destinations Beranda, Katalog, Pinjaman, Akun. Height 56 plus
  bottom safe area. Active item: `primary` icon and label plus a `surface-2` pill behind the icon.
- Sticky bottom actions (borrow bar) sit above the bottom navigation and the safe area, never
  under it.
- Touch targets at least 44 x 44.

## Components

Each client keeps one implementation of each: primary/secondary/ghost button (with loading state),
search field (clear button, focus ring), book cover, book card (grid and list variants), shelf
(horizontal list with section header and "Lihat semua"), category chip, status badge (icon plus
label), section header, info card, bottom sheet, dialog, empty state, loading skeleton, error state
with retry, form field.

## Motion

- Durations 150 to 250 ms; ease `cubic-bezier(0.2, 0.8, 0.2, 1)`; sheets use a spring.
- Press feedback on cards and buttons (scale 0.98 or opacity), hero fade-up on first load,
  skeletons while loading.
- Respect reduced motion (Flutter `MediaQuery.disableAnimations`, CSS `prefers-reduced-motion`):
  no transforms, instant state changes.
- No continuous or looping decoration.

## Data honesty

Show only data the API returns. No invented ratings, progress, counts or loans. Hide a block when
its data is empty instead of filling it with examples.
