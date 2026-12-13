---
name: farmwise-ui
description: Use when adding or changing theme tokens (colour, type, spacing, radius) or a shared widget in lib/core/widgets (button, input, status pill, card, stat tile, list row, empty/error/loading view, photo picker). Keeps one design system for the whole app.
---

# FarmWise UI: tokens and shared widgets

The design source is `docs/DESIGN.md` (tokens, components, do's and don'ts) and
`docs/design/design-conventions.md` §3 (how tokens map to Flutter).
**Henok owns `lib/app/theme/` and `lib/core/widgets/`.** Others propose changes in a PR and tag Henok.

## Tokens (only these files may contain hex values or raw sizes)

```text
lib/app/theme/fw_colors.dart       FwColors.field = Color(0xFF00774A) …
lib/app/theme/fw_typography.dart   TextTheme with Outfit, sizes in sp
lib/app/theme/fw_spacing.dart      FwSpacing.s1 = 4, s2 = 8, s3 = 12, s4 = 16, s6 = 24, s8 = 32 …
lib/app/theme/fw_radius.dart       chip 8, control 10, card 12, sheet 20, pill = full
lib/app/theme/fw_theme.dart        ThemeData(useMaterial3: true, …)
```

Colour names (from `docs/DESIGN.md`): Field `#00774A`, Field Deep `#005C39`, Field Tint `#D6F0E1`,
Sprout `#0BEB5E`, Forest `#062A1C`, Mist `#F2F4F0`, Surface `#FFFFFF`, Ink Muted `#3F4A44`,
Ink Soft `#5F6A64`, Line `#DDE3DC`, Danger `#B42318`, Danger Tint `#FDE8E6`.

To add a token: add it to `docs/DESIGN.md` first (same PR), then to the theme file.
Never add a one-off colour in a widget.

## Shared widgets (`lib/core/widgets/`)

Before creating a widget, search `lib/core/widgets/`. If something close exists, extend it with a
variant instead of making a copy. The expected set (from `docs/DESIGN.md` → Components):

| Widget | Variants / states |
|---|---|
| `FwButton` | primary, secondary, danger · default, pressed, disabled, loading · min 48dp · one primary per screen |
| `FwTextField` | text, phone, password (show/hide), multiline, select · label above, helper/error below |
| `FwStatusPill` | attention (Sprout/Forest), done, failed, pending · **always has words** |
| `FwCard` | standard, compact, notification (Forest) · radius 12 · **no shadow** |
| `FwStatTile` | default, accent · value, loading, unavailable, zero |
| `FwListRow` | case, referral, inbox · whole row tappable |
| `FwEmptyView`, `FwErrorView`, `FwLoadingView` | message + next action / retry |
| `FwPhotoPicker` | camera / gallery sheet, preview, replace, error |

## Steps for a new or changed widget

1. **Test first:** `test/core/widgets/<widget>_test.dart`. Check each variant renders,
   the tap target is ≥ 48dp (`tester.getSize(...)`), and the semantic label is present.
2. Build it with tokens only. Accept text as a parameter (callers pass ARB strings).
3. Check at 200% text size: nothing is clipped; buttons and pills grow or wrap.
4. `flutter test` and `flutter analyze` pass.

## Hard rules (from `docs/DESIGN.md`)

- No shadows on cards, tiles or tables. No gradients except the round logo.
- Headings weight 500 (never 700). Wordmark 600.
- Sprout: never as text on light backgrounds; at most ~10% of a screen.
- Never communicate status by colour alone.
- Light theme only for now.
