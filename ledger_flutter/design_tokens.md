# Ledger design token inventory

The Flutter theme was transcribed from the Ledger Figma variables, local styles, and component bindings. [Ledger Figma file](https://www.figma.com/design/mqAzNvdYVj8Uq4i6bhxMzZ/Ledger-UI-UX)

| Collection | Modes | Variables | Flutter representation |
| --- | --- | ---: | --- |
| Palette | Mode 1 | 74 colors | `LedgerPalette` |
| Theme | Dark, Light | 106 colors | `LedgerColorScheme` |
| Typography | Value | 33 variables | `LedgerTypography` |
| Layout | Mode 1 | 29 numeric variables | `LedgerSpacing`, `LedgerLayout`, `LedgerRadius` |
| Prototype — Mobile Receipt OCR | Mode 1 | 32 strings | Out-of-scope prototype states and sample content |

All 24 text styles use Inter. The Flutter styles preserve font weights, absolute letter spacing, and line heights as ratios of font size. The variable font is bundled for offline use. [Inter source and OFL license](https://github.com/google/fonts/tree/main/ofl/inter)

The Theme collection has 104 palette aliases and two literal glass colors per mode. Glass surface alpha is 84% and glass border alpha is 45%. The two effect styles supply the 20 px navigation background blur and matching shadows with a 24 px blur, an offset of 0 × 8 px, zero spread, and 12% black.

| Page | Nodes with bound variables | Component nodes and instances | Referenced text styles |
| --- | ---: | ---: | ---: |
| UI Kit | 2645 | 493 | 24 |
| Components | 1651 | 627 | 15 |
| Desktop | 2626 | 712 | 11 |
| Mobile | 1999 | 557 | 14 |

The audit found no unresolved variable references and no local paint or grid styles. The Layout collection has no breakpoint or border-width variables. Component inspection supplied the 1 px standard stroke, 2 px selected or focused stroke, and 1.5 px chart-bar stroke exposed by `LedgerLayout`.

## Fixed component reference sizes

These authored values describe component variants. They document the source geometry without imposing screen widths on responsive Flutter layouts. Variable-bound dimensions live in `LedgerLayout`.

| Component | Fixed width in px | Fixed height in px |
| --- | --- | --- |
| Input/Text Field | 272 | Uses a variable or content size |
| Input/Select | 272 | Uses a variable or content size |
| Input/Amount | 272 | Uses a variable or content size |
| Input/Textarea | 272 | Uses a variable or content size |
| Input/Date | 272 | Uses a variable or content size |
| Navigation/Bottom Item | 76 | Uses a variable or content size |
| Display/Progress | 300 | 8 |
| Transaction/Row | 440 | Uses a variable or content size |
| Card/Budget | 288 | Uses a variable or content size |
| Overlay/Dialog | 400 | Uses a variable or content size |
| Overlay/Menu Item | 220 | Uses a variable or content size |
| Chart/Bar | 24 | 96 |
| Navigation/User Profile | 178 | Uses a variable or content size |
| Chart/Donut Chart | 520, 320 | Uses a variable or content size |
| Chart/Line Chart | 520 | Uses a variable or content size |
| Chart/Bar Chart | 520 | Uses a variable or content size |

## Motion

Figma defines no shared motion variables or reusable transitions on the inspected component variants. `LedgerMotion` uses a developer-defined 200 ms ease-in-out theme transition.

## UI and navigation refinements

The desktop sidebar uses a 228 px width and 10 by 6 px item padding. Desktop
feature scrollbars occupy a 16 px gutter, with a 6 px thumb. The mobile
selection indicator and the floating bar share the pill radius.

Primary and destructive button hovers blend neighboring palette colors.
Navigation and unfilled controls use low-opacity interaction tints, with
stronger tints on press. Focus rings are resolved separately from background
tints.

The profile popup is 156 px wide, with 36 px rows and 16 px icons. It fades
in over 150 ms and out over 110 ms. Mobile branch slides and the shared
indicator settle over 250 ms. Reduced motion disables these animations.
