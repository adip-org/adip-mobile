# FarmWise: Design Conventions and Implementation Decisions

What the team needs to agree on and set up so that `PRODUCT.md`, `DESIGN.md` and the brand guidelines are used consistently in the unified Flutter application for farmers and extension workers. Items marked **Decide** require team approval; other items are proposed conventions. Revision dated 2026-12-09; this is not evidence of an approved baseline. The backend remains NestJS; no separate web frontend is required for the course release.

## 1. Where the files go

| File | Location in mobile repository |
|---|---|
| `PRODUCT.md` | Repository root |
| `DESIGN.md` | Repository root |
| This file | `docs/design/design-conventions.md` (replaces the uploaded `suggestion.md`) |
| `.impeccable/design.json` | Repository root `.impeccable/`, only if generated and verified by the selected tooling |
| Brand guidelines | `docs/brand/` (approved export when available) |
| Brand assets and fonts | `src/mobile/assets/brand/` and `src/mobile/assets/fonts/`, relative to actual Flutter app root |

- The product platform remains `android` because Android is the course release target. iOS and a future web portal may reuse the design later; neither is a separate current deliverable.
- Commit these three Markdown documents. Commit generated design context only if reviewed and free of secrets; do not ignore `.impeccable/` wholesale if intentionally tracking its design configuration.
- **Decide:** Eyobed owns the product/scope record; Henok is proposed owner of the visual system and its implementation. Keep one authoritative frontend design, not separate copies by role. Link the backend project requirements and contract revisions rather than duplicating them.
- Once approved, `DESIGN.md` supersedes earlier provisional UI colours (including `#237346` in the existing UI guide). Update `docs/design/ui-standards.md` and the root README through a reviewed PR; keep their navigation and integration instructions intact.
- Paths below assume the agreed `src/mobile/` app directory. If the existing Flutter project is at repository root, use its actual `lib/` and `assets/` paths; do not create another application.

## 2. Configuration management

These documents are candidate configuration items. Suggested entries for the existing master CI register, pending collision checks and CCB approval:

| Proposed CI ID | Item | Path |
|---|---|---|
| ADIP-REQ-PRD-001 | Product record | `PRODUCT.md` |
| ADIP-ARC-DSN-001 | Design system | `DESIGN.md` (generated design context if adopted) |
| ADIP-DOC-BRD-001 | Brand guidelines | exported PDF in `docs/brand/` |
| ADIP-ARC-AST-001 | Logo and brand assets | `src/mobile/assets/brand/` (see section 5) |
| ADIP-DOC-DSN-001 | Design implementation conventions | `docs/design/design-conventions.md` |

Use actual versions/revisions, owner, category, path, status and baseline in the register. Planned or unavailable assets are not complete CIs. Changes to approved baselined items follow the SCMP change-control procedure; retain original baseline tags. Record actual review and approval evidence; no retroactive claims.

## 3. Tokens in code

Use the token names from DESIGN.md everywhere, so a designer, a developer and an AI agent all say "Field" and mean `#00774A`.

**Flutter:** one theme folder, no hex codes inside widgets.

```
lib/app/theme/
  fw_colors.dart       // static const field = Color(0xFF00774A); ...
  fw_typography.dart   // TextTheme mapped to the roles below
  fw_spacing.dart      // s1 = 4, s2 = 8, s3 = 12, s4 = 16, s6 = 24 ...
  fw_radius.dart       // shared radii
  fw_theme.dart        // ThemeData(useMaterial3: true, colorScheme: ..., textTheme: ...)
```

Proposed `ColorScheme` mapping: `primary` Field, `onPrimary` white, `secondary` Field, `onSecondary` white; use Sprout as a dedicated attention token, not the automatic colour for every secondary control, `surface` white, `onSurface` Forest, `error` Danger, scaffold background Mist.

Suggested `TextTheme` mapping (sp, so it follows the phone's font-size setting): `displaySmall` 32, `headlineMedium` 28, `titleLarge` 22, `titleMedium` 18, `bodyLarge` 16, `bodyMedium` 14, `labelSmall` 12, all Outfit. Use 36sp with tabular figures for the custom Number role. Preserve the weights and line heights from `DESIGN.md`; let Flutter text scaling apply.

**Lint rule (suggested):** no raw hex colours or pixel font sizes outside the theme files. Check in code review; add an automated check only if the team implements and verifies it. Keep shared components in `lib/core/widgets/` and agree new tokens with Henok.

## 4. Fonts

- **Flutter:** bundle the Outfit font files (weights 400, 500 and 600) in `assets/fonts/` relative to the Flutter app root and declare them in `pubspec.yaml`, rather than downloading at runtime, so text looks right on slow connections.
- **Amharic (later):** add Noto Sans Ethiopic the same way and list it as the fallback family. The original proposal identifies both fonts as SIL Open Font License fonts; retain and verify the actual license files for the assets used. This package does not supply font binaries.

## 5. Logo and brand assets

Export the approved logo from the design canvas once, then never redraw it in code. The following is the proposed asset list, not a claim that files exist. Keep SVG display support and app-icon generation dependencies coordinated with Henok.

```
assets/brand/
  fw-icon-gradient.svg        // round badge, app icon, splash, sign-in only
  fw-mark-field.svg           // flat mark, Field
  fw-mark-white.svg           // flat mark on dark or photo
  fw-mark-forest.svg
  fw-lockup-primary-field.svg // icon beside the name
  fw-lockup-secondary-field.svg // icon above the name
  app-icon-1024.png           // from fw-icon-gradient
```

File naming: `fw-<asset>-<variant>-<colour>.<ext>`, lowercase with hyphens.

**Decide:** convert the "FarmWise" wordmark to outlined paths in the SVG lockups so it doesn't depend on the font being installed.

## 6. Copy and language

- Put user-facing strings in Flutter ARB files (`lib/l10n/app_en.arb`) from day one. Coordinate `flutter_localizations`, `intl` and `gen_l10n` configuration with Henok; English only is required now.
- Key naming: lowerCamelCase Dart-compatible ARB keys, for example `caseDetailReplyTitle` and `homeReportButton`. Avoid dotted keys that cannot become Dart identifiers. Use placeholders for dynamic values, not concatenated sentences.
- Leave about a third more width for Amharic and allow buttons and pills to wrap to two lines.
- Follow the voice in PRODUCT.md: plain, warm, honest, short. Always say what happens next.

## 7. Case status names

Separate the overall case lifecycle from the AI assessment outcome. The following mobile semantic states match the current README's proposed model. They are not confirmed server wire values; map them to the approved OpenAPI enums rather than hardcoding a second competing backend enum.

| Proposed case state | Farmer sees | Expert sees | Pill |
|---|---|---|---|
| `draft` (local UI only) | Not submitted | Not visible | Neutral |
| `submitted` | Checking your photo | Submitted, if authorized and exposed | Neutral / pending indicator |
| `assessed` | Early answer ready | Preliminary answer ready | Done (Line) |
| `referred` | Sent to an expert | Pending review | Attention (Sprout) |
| `answered` | Expert replied | Answered | Done (Line); unread reply indicated separately |

```mermaid
stateDiagram-v2
    [*] --> draft
    draft --> submitted: server saves case
    submitted --> assessed: preliminary result available
    submitted --> referred: unclear/unsupported/uncertain/failed
    assessed --> referred: farmer requests review
    referred --> answered: worker saves reply
```

| Proposed AI outcome | Presentation |
|---|---|
| Pending | Assessment in progress; no fabricated result |
| Successful | Preliminary feedback, not a guaranteed diagnosis |
| Uncertain | We're not sure; show confirmed referral state and next step |
| Unsupported | This crop/image is not supported; show confirmed referral state |
| Failed | We couldn't check this photo; show the failed assessment and referral status separately |

A failure is an assessment outcome, not a terminal case state. Do not mark a referral or reply successful until server confirmation. A new reply/unread notification is distinct from the lifecycle. Do not introduce reopening/closed states or resubmission without an agreed contract. The mobile app obtains assessment data through the crop/review interfaces, never through the internal AI service.

**Decide:** Henok, Daniel and Eyobed agree exact state values, triggers, DTO fields, referral failure handling and labels with backend owners. Until then, keep mock states provisional and preserve the canonical backend contract as authoritative.

## 8. Changes from the brand guidelines to approve

These came up while writing DESIGN.md. The brand guidelines deck should be updated to match once the team agrees.

1. **Button height.** The deck says 44px. Revised `DESIGN.md` specifies at least 48dp touch targets for both roles, with controls allowed to grow for accessibility.
2. **New colours.** DESIGN.md adds Field Deep (hover), Field Tint, Ink Muted, Ink Soft, Line and Danger. These are proposed additions for pressed states, dividers and error messages.
3. **Shadows.** The brand board was flat. DESIGN.md allows two soft shadows, only for sheets, menus, dialogs and toasts.
4. **Mobile type sizes.** The original scale includes desktop sizes. Revised `DESIGN.md` uses the smaller mobile sp values for both roles (for example 32sp Display rather than 56). The YAML retains compatible units as notation, not CSS implementation.

## 9. Still open

- **Photos:** replace the East Asian rice farmer photo with photos of Ethiopian farmers and crops that the team has rights to use.
- **Dark mode:** not designed; light theme only in the initial release.
- **Target devices and network:** Android API 24 is a proposed minimum; verify the pinned SDK/plugins and actual devices. Test ~360dp and ~600dp widths and 200% text scaling; agree network conditions and performance targets. No offline sync.
- **Charts:** optional in the Flutter report screens. Follow the proposed flat chart and accessibility conventions in `DESIGN.md`; no invented data or unreviewed dependencies.

## 10. Using Impeccable from here

- Impeccable is optional. If the team selects and installs a compatible version, run its documented commands from the mobile repository root so it can read `PRODUCT.md` and `DESIGN.md`. Do not make it a prerequisite for development.
- The original source states that its context loader could not run. These revised files have not undergone Impeccable validation either; run `/impeccable doctor` if supported by the installed version. No `.impeccable/design.json` was supplied.
- If supported, use `/impeccable document`, `/impeccable audit` and `/impeccable polish` to inspect actual screens. Treat generated changes as proposals; do not silently overwrite controlled design records. Follow course AI-use and attribution rules. Human review, Flutter tests and device evidence remain necessary.

## 11. Contribution and design handoff

- Use `CONTRIBUTING.md` for feature branches, Conventional Commits, independent review and approved CR references. Example: `docs(mobile): align FarmWise design with role-based Flutter`.
- Henok prepares the shared theme/widgets. Habib owns shared login; Henok farmer screens; Daniel preliminary assessment display; Eyobed expert screens; Dureti inbox; Robel report screens with Eyobed responsible for actual SCD integration contribution, subject to the course's membership rules.
- Each feature owner uses the same design system and mock contracts, documents loading/empty/error/success states, and provides screenshots from synthetic fixtures with mode labelled.
- Link Figma designs and brand exports when available; the brand deck, asset exports and generated design context were not supplied for this revision. The team still needs to review them and reconcile the new visual tokens with the existing UI guide.
