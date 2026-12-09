---
name: FarmWise
description: Every crop gets an answer. Crop health reporting with AI first and local experts when it matters.
colors:
  field: "#00774A"
  field-deep: "#005C39"
  field-tint: "#D6F0E1"
  sprout: "#0BEB5E"
  forest: "#062A1C"
  mist: "#F2F4F0"
  surface: "#FFFFFF"
  ink-muted: "#3F4A44"
  ink-soft: "#5F6A64"
  line: "#DDE3DC"
  danger: "#B42318"
  danger-tint: "#FDE8E6"
typography:
  display:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "2rem"
    fontWeight: 500
    lineHeight: 1.07
    letterSpacing: "-0.02em"
  headline:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "1.75rem"
    fontWeight: 500
    lineHeight: 1.1
    letterSpacing: "-0.02em"
  title-lg:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "1.375rem"
    fontWeight: 500
    lineHeight: 1.21
    letterSpacing: "-0.01em"
  title:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "1.125rem"
    fontWeight: 500
    lineHeight: 1.3
  body:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: 1.5
  body-sm:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 400
    lineHeight: 1.43
  label:
    fontFamily: "Outfit, 'Noto Sans Ethiopic', Arial, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: "0.05em"
  number:
    fontFamily: "Outfit, Arial, sans-serif"
    fontSize: "2.25rem"
    fontWeight: 500
    lineHeight: 1
    letterSpacing: "-0.02em"
    fontFeature: "'tnum' 1"
rounded:
  chip: "8px"
  control: "10px"
  card: "12px"
  panel: "20px"
  pill: "999px"
spacing:
  "1": "4px"
  "2": "8px"
  "3": "12px"
  "4": "16px"
  "6": "24px"
  "8": "32px"
  "12": "48px"
  "16": "64px"
components:
  button-primary:
    backgroundColor: "{colors.field}"
    textColor: "{colors.surface}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    padding: "0 20px"
    height: "48px"
  button-primary-hover:
    backgroundColor: "{colors.field-deep}"
    textColor: "{colors.surface}"
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.forest}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    padding: "0 16px"
    height: "48px"
  button-secondary-hover:
    backgroundColor: "{colors.mist}"
    textColor: "{colors.forest}"
  button-danger:
    backgroundColor: "{colors.danger}"
    textColor: "{colors.surface}"
    rounded: "{rounded.control}"
    padding: "0 20px"
    height: "48px"
  input:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.forest}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    padding: "0 12px"
    height: "48px"
  card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.forest}"
    rounded: "{rounded.card}"
    padding: "16px"
  stat-tile-accent:
    backgroundColor: "{colors.field}"
    textColor: "{colors.surface}"
    rounded: "{rounded.card}"
    padding: "16px"
  status-pill-attention:
    backgroundColor: "{colors.sprout}"
    textColor: "{colors.forest}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "4px 10px"
  status-pill-done:
    backgroundColor: "{colors.line}"
    textColor: "{colors.forest}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "4px 10px"
  status-pill-failed:
    backgroundColor: "{colors.danger-tint}"
    textColor: "{colors.danger}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "4px 10px"
  chip-filter:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.forest}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.chip}"
    padding: "6px 12px"
  chip-filter-selected:
    backgroundColor: "{colors.forest}"
    textColor: "{colors.mist}"
  nav-bottom:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-soft}"
    typography: "{typography.body-sm}"
  nav-bottom-selected:
    backgroundColor: "{colors.field-tint}"
    textColor: "{colors.field}"
  notification-card:
    backgroundColor: "{colors.forest}"
    textColor: "{colors.mist}"
    rounded: "{rounded.card}"
    padding: "16px 20px"
---

# Design System: FarmWise

## Overview

Revision status: proposed Flutter-only frontend design, dated 2026-12-09. This file is the proposed visual source of truth for both roles, subject to team approval. Brand deck and asset exports have not been revalidated. The YAML retains tool-friendly CSS-style units: map px to logical dp and rem to the stated mobile text sizes at a 16-unit reference; Flutter must respect system text scaling. Control heights are minimums, not fixed heights. Hover tokens describe pressed/hover equivalents where supported.

**Creative North Star: "The Sprouting Seed"**

FarmWise turns a worrying photo from the field into growth. The interface is calm green ground, Mist and white, with Field green doing the work and a small, bright Sprout accent breaking through exactly where something needs attention: a new reply, a case waiting for review, the one action that matters. Brightness is earned, never decorative.

Screens are compact and precise. The extension-worker dashboard is a dense, scannable arrangement of flat tiles set 8dp apart, close in spirit to a modern farm operations dashboard. The farmer and expert interfaces share the same Flutter tokens and Android-sized touch targets, so they stay quick to read in daylight and quick to tap with one hand. Surfaces are flat and tonal at rest; soft shadows appear only on things that float above the page.

Type is Outfit throughout: round, geometric and friendly, with large medium-weight numbers for the figures that matter. When Amharic is introduced, use Noto Sans Ethiopic at the same sizes, with room for longer text. English is the initial release language.

**Key Characteristics:**
- Calm Mist and white grounds with Field green as the working colour.
- Sprout as a scarce signal colour, always carrying Forest text.
- Compact, flat tiles 8dp apart with 16dp inside.
- Outfit at medium weight for headings and big numbers.
- Soft shadows only on sheets, menus, dialogs and toasts.
- The gradient lives only inside the round brand icon.

## Colors

A family of greens from seed to forest on a near-white field, with one red reserved for failure.

### Primary
- **Field** (#00774A): the working brand colour. Primary buttons, selected states, links, the accent stat tile and the flat logo on light grounds. White text on Field has a calculated contrast ratio of 5.62:1.
- **Field Deep** (#005C39): hover and pressed state for anything Field.
- **Field Tint** (#D6F0E1): quiet selected rows and text on Field surfaces where white is too loud.

### Secondary
- **Sprout** (#0BEB5E): the signal. Status pills that need attention (pending, referred, new reply), the unread dot on an appropriate contrasting surface. Forest text on Sprout has a calculated contrast ratio of 9.63:1.

### Neutral
- **Forest** (#062A1C): primary text, notification cards and dark sections.
- **Mist** (#F2F4F0): the app and page background; also light text on Forest.
- **Surface** (#FFFFFF): cards, inputs, sheets and table bodies on Mist.
- **Ink Muted** (#3F4A44): body copy and secondary text on light grounds.
- **Ink Soft** (#5F6A64): captions, timestamps and placeholder text.
- **Line** (#DDE3DC): dividers, input borders and the neutral "done" pill.

### Tertiary
- **Danger** (#B42318) with **Danger Tint** (#FDE8E6): failed AI assessments, form errors and destructive actions only.

### Named Rules
**The Sprout Ration Rule.** Sprout covers no more than a tenth of any screen and is never used as text or icon colour on Mist or white, where it fails contrast. When used as a fill, it carries Forest text. Sprout text is permitted on Forest only; on light backgrounds use Field or Forest instead.

**The Honest Status Rule.** Colour never carries a status alone. Every pill and badge says its state in words.

**The One Gradient Rule.** The only gradient in FarmWise is inside the round brand icon (app icon, splash, sign-in). Screens, buttons and charts stay flat.

## Typography

**Display Font:** Outfit (bundled; platform sans-serif fallback)
**Body Font:** Outfit (bundled; platform sans-serif fallback)
**Amharic (future):** Noto Sans Ethiopic at the same sizes and weights; verify bundled font and licensing before enabling

**Character:** one round, geometric family carries everything. Medium weight gives headings and numbers presence without shouting; regular weight keeps body copy light.

### Hierarchy
- **Display** (500, 32sp, 1.07): expert dashboard page titles and farmer home greeting.
- **Headline** (500, 28sp, 1.1): section titles and empty-state headings.
- **Title Large** (500, 22sp, 1.21): card group titles and dialog titles.
- **Title** (500, 18sp, 1.3): card titles, case names and list item titles.
- **Body** (400, 16sp, 1.5): all running text, buttons and inputs. Keep running text readable and avoid overly long lines on wide screens.
- **Body Small** (400, 14sp, 1.43): metadata, table cells and helper text.
- **Label** (500, 12sp, 0.05em, uppercase in English only): eyebrows, column headers and pill text. Amharic labels are never uppercased or letter-spaced.
- **Number** (500, 36sp, tabular figures): stat tiles and big counts.

### Named Rules
**The Medium Voice Rule.** Headings use weight 500, not bold. Weight 600 is kept for the wordmark only.

**The Room for Amharic Rule.** Never fix the width of a text container to its English string; allow at least a third more space and two lines in buttons and pills.

## Layout

Spacing moves in 4dp steps: 4, 8, 12, 16, 24, 32, 48, 64.

**Shared Flutter layout:** 16dp screen padding, 8dp between tiles and list cards, 12dp inside compact cards and 16dp inside larger ones. Content respects safe areas, keyboard insets and scrollable layouts. Test ~360dp and ~600dp widths; do not lock orientation or clip long labels.

**Farmer interface:** Home, Cases and Inbox in a bottom navigation bar. Provide one prominent New report action on Home. Keep login, submission, case details and notifications easy to reach.

**Expert interface:** Home, Review and Reports in a bottom navigation bar. Use compact stat tiles, a scannable review list, a focused case/reply screen and date/status filters. On narrow screens use one or two columns only where content fits; on wider screens adapt the grid or use a navigation rail if needed. Use responsive cards or horizontally scrollable tables with clear headers for reports. No separate web sidebar or desktop portal is required.

Logout is accessible from either role shell. The router uses the authenticated server role; role-based UI does not replace backend access checks. See `docs/design/ui-standards.md` for route ownership.

### Named Rules
**The Eight Apart Rule.** Tiles and cards in a group sit 8dp apart with 16dp inside. Larger gaps (24, 32) separate groups, never items.

## Elevation & Depth

Flat and tonal at rest: depth comes from white surfaces on Mist and Forest panels on light grounds, not from shadows. Cards, tiles, tables and list items have no shadow. Soft shadows appear only on elements that float above the page and can be dismissed: bottom sheets, menus and dropdowns, dialogs, toasts and snackbars.

### Shadow Vocabulary
- **Float Low** (Flutter shadow: offset (0, 2), blur radius 8, Forest at 8% opacity): menus, dropdowns, popovers, toasts.
- **Float High** (Flutter shadow: offset (0, 12), blur radius 32, Forest at 14% opacity): dialogs and bottom sheets, with a Forest scrim at 40% behind them.

### Named Rules
**The Only Floaters Cast Shadows Rule.** If it does not float above the page, it is flat. Never add a shadow to a card to make it look important; use Field or Forest fill instead.

## Shapes

Gently rounded, never pill-shaped except for status. Chips 8dp, buttons and inputs 10dp, cards and tiles 12dp, sheets and large panels 20dp, status pills fully round. Borders are 1dp Line where needed (inputs, secondary buttons, table rows). The seed's corner, one square corner opposite one round one, is a brand motif for illustration and photo frames only, not for UI controls.

## Components

### Buttons
- **Shape:** gently rounded (10dp).
- **Primary:** Field with white text, minimum 48dp tall for both roles, 20dp side padding.
- **Pressed / Focus:** Field Deep on press (and hover where supported); a visible 2dp Field focus outline where supported.
- **Secondary:** white with Forest text and a 1dp Line border; Mist on press or hover.
- **Danger:** Danger with white text, for destructive actions only.
- **One primary per view.** A screen or dialog has at most one Field button.

### Chips
- **Style:** white with a 1dp Line border and Forest text, 8dp corners.
- **State:** selected filters turn Forest with Mist text.

### Status Pills
- **Attention** (Sprout, Forest text): pending review, referred, new reply.
- **Done** (Line, Forest text): assessed (preliminary result ready), answered.
- **Failed** (Danger Tint, Danger text): AI assessment failed (assessment outcome, not a terminal case status).
- Always fully round, label type, with the state written in words.

### Cards / Containers
- **Corner Style:** 12dp.
- **Background:** Surface on Mist.
- **Shadow Strategy:** none (see Elevation).
- **Border:** none by default; 1dp Line only where a white card sits on white.
- **Internal Padding:** 16dp; 12dp for compact list cards on the app.

### Stat Tiles
- Label in Body Small, value in Number type. One tile per group may be the accent tile (Field fill, white value, Field Tint label).

### Inputs / Fields
- **Style:** white, 1dp Line border, 10dp corners, minimum 48dp tall for both roles.
- **Focus:** border turns Field with a 2dp Field focus ring.
- **Error:** border and helper text turn Danger; the message says how to fix it.
- **Disabled:** Mist fill with Ink Soft text.

### Navigation
- **Shared bottom bar:** Surface with Ink Soft icons and labels; the active destination uses Field with a Field Tint indicator. Use role-specific destinations defined in Layout.
- **Wider layout:** optional responsive navigation rail using the same colour and selection rules, not a separate application.

### Notification Card (signature)
A Forest card with a Sprout heading ("Expert replied") and Mist body text, linking to the case. It is the one dark element on the farmer home screen so a reply is impossible to miss.

## Screen States and Accessibility

- **Loading:** show a progress indicator or skeleton without displaying a previous user's private data. During upload show progress and prevent duplicate submission.
- **Empty:** explain what is absent and give an appropriate next action (new report, refresh or return to queue).
- **Recoverable error:** use plain language, a retry action where safe, and no raw stack traces. Network errors do not imply offline storage or sync. Do not show success until the server confirms it.
- **Pending assessment / referral:** show the saved case and next step. Label AI feedback as preliminary; show worker replies separately. Use `docs/design/design-conventions.md` for the provisional case/assessment mapping.
- **Success:** confirm the saved action; refresh the authoritative state and show the next step. Do not invent case counts, AI confidence, or expert reply times.
- **Session expired / forbidden:** use the shared session handler; do not expose protected content. Clear private data on logout/account change.
- All interactive targets are at least 48dp; allow buttons and pills to grow/wrap at 200% text scaling. Provide semantic labels, visible focus and accessible error text. Do not rely on colour alone.

## Reports and Statistics

Use text-labelled stat tiles for pending cases, answered cases and average reply time, based on the same authorized filters as the list and Excel export. Show an explicit empty state or unavailable metric instead of a fabricated zero. Charts are optional for the course release; if used, choose flat Field/Forest marks on light surfaces, labelled axes and values, no gradients, and reserve Sprout for attention rather than decoration. Provide a readable text/table equivalent. Do not introduce a new chart dependency without review.

## Flutter Implementation and Handoff

Henok owns the shared design foundation in `src/mobile/lib/app/theme/` (or the actual Flutter app's `lib/app/theme/`): `fw_colors.dart`, `fw_typography.dart`, `fw_spacing.dart`, `fw_radius.dart`, and `fw_theme.dart`. Shared widgets belong under `lib/core/widgets/`. Consume `ThemeData`, shared tokens and widgets rather than local hex values or font systems. See `docs/design/design-conventions.md` for assets, fonts and localization. Light theme only for the initial release; dark mode is not designed. Once this design is approved, reconcile earlier provisional colours in `docs/design/ui-standards.md` and the root README; this file governs visual tokens, not API contracts.

## Do's and Don'ts

### Do:
- **Do** set screens on Mist (#F2F4F0) with white cards and Field (#00774A) as the working colour.
- **Do** keep tiles 8dp apart with 16dp inside.
- **Do** write every status in words on its pill.
- **Do** use the flat mark in headers and the gradient icon only for the app icon, splash and sign-in.
- **Do** make touch targets at least 48dp for both roles.

### Don't:
- **Don't** use Sprout as text on light grounds or cover more than a tenth of a screen with it.
- **Don't** add gradients anywhere except the round brand icon.
- **Don't** put shadows on cards, tiles or tables.
- **Don't** use bold (700) for headings; use 500.
- **Don't** bake text into images or fix text widths to English strings.
