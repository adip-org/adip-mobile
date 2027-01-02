# AGENTS.md: FarmWise mobile app (adip-mobile)

**Every AI assistant and every person must read this whole file before changing anything.**
It is short on purpose. If anything else disagrees with this file, this file wins.

FarmWise is one Flutter app for two roles: **farmers** report sick crops,
**extension workers** (experts) review and reply. The backend is the separate
`adip-org/adip-backend` repo.

---

## 1. Do every task in this order

1. **Read this file.**
2. **Find your task in the table in section 2.** Open that skill's `SKILL.md` and follow it step by step.
3. **Building something new or changing behaviour?** First follow
   `.agents/skills/superpowers/brainstorming/SKILL.md`, then
   `.agents/skills/superpowers/writing-plans/SKILL.md`.
   Skip this only when the task is tiny and fully specified (a typo, one colour, one label).
4. **Write the test first:** `.agents/skills/superpowers/test-driven-development/SKILL.md`.
5. **Something broken?** Follow `.agents/skills/superpowers/systematic-debugging/SKILL.md`. Do not guess fixes.
6. **Before you say "done":** run every command in section 6 and follow
   `.agents/skills/superpowers/verification-before-completion/SKILL.md`.
7. **Commit and open a pull request:** `.agents/skills/commit-and-pr/SKILL.md`.

If your tool cannot open files by itself, ask the person to paste the skill file to you.

---

## 2. Which skill to use

| Your task | Skill to open |
|---|---|
| Build or change a **screen** (anything in `docs/design/screens/`) | `.agents/skills/add-screen/SKILL.md` |
| **Connect** the app to a backend endpoint, or add a model/repository/fake | `.agents/skills/connect-endpoint/SKILL.md` |
| Add or change a **colour, font, spacing, or shared widget** (button, input, pill, card…) | `.agents/skills/farmwise-ui/SKILL.md` |
| **Commit, push, open a PR** | `.agents/skills/commit-and-pr/SKILL.md` |
| Plan a new feature | `superpowers/brainstorming` → `superpowers/writing-plans` |
| Fix a bug or failing test | `superpowers/systematic-debugging` |
| Review someone's code / answer review comments | `superpowers/requesting-code-review` / `superpowers/receiving-code-review` |

Superpowers skills are in `.agents/skills/superpowers/` (see its `README.md`).

---

## 3. Project facts

| Thing | Value |
|---|---|
| Flutter app location | **repository root** (`lib/`, `test/`, `pubspec.yaml`). Docs that say `src/mobile/` mean the root. |
| Target | Android first, English only, ready for Amharic / Afaan Oromo later |
| State management | Riverpod |
| HTTP | Dio (one shared client in `lib/core/network/`) |
| Navigation | GoRouter (`lib/app/router.dart`) |
| Token storage | flutter_secure_storage (`lib/core/storage/`) |
| Theme tokens | `lib/app/theme/` (`fw_colors.dart`, `fw_typography.dart`, `fw_spacing.dart`, `fw_radius.dart`, `fw_theme.dart`) |
| Shared widgets | `lib/core/widgets/` |
| Strings | ARB files in `lib/l10n/` (never hard-code user text in widgets) |
| Screen designs | `docs/design/screens/` (index in its `README.md`) |
| Design rules | `docs/DESIGN.md`, `docs/design/ui-standards.md`, `docs/design/design-conventions.md` |
| API rules and fixture IDs | `docs/contracts/mobile-contracts.md`; backend `docs/contracts/openapi.draft.yaml` |

### Folder layout

```text
lib/
  app/        app.dart, router.dart, theme/
  core/       config/, network/, storage/, models/, widgets/
  features/<feature>/
    data/models/         JSON <-> Dart
    data/repositories/   <name>_repository.dart (interface)
                         http_<name>_repository.dart (real, Dio)
                         fake_<name>_repository.dart (fixtures)
    presentation/providers/
    presentation/screens/
    presentation/widgets/
  l10n/
test/        mirrors lib/ exactly
```

Feature folder names: `auth`, `farmer_dashboard`, `crop_reporting`, `case_history`,
`ai_assessment`, `expert_dashboard`, `expert_review`, `notifications`, `report_management`, `account`.

### Who owns what (ask before editing someone else's folder)

| Owner | Owns |
|---|---|
| Habib | `features/auth/`, `features/account/`, `core/storage/`, login UI, design |
| Henok | `app/` (router, theme), `core/` (network, config, widgets), `pubspec.yaml`, farmer features |
| Daniel | `features/ai_assessment/`, CI, Android build |
| Eyobed | `features/expert_dashboard/`, `features/expert_review/` |
| Dureti | `features/notifications/` |
| Robel + Eyobed | `features/report_management/` |

---

## 4. Rules

**Always**
- Data flows **screen → provider → repository interface → Dio**. Screens never call Dio.
- Every repository has a **real** and a **fake** version with the same interface.
  `USE_MOCKS=true` picks the fake one. Same screens in both modes.
- Every data screen has these states: **loading, empty, error (with retry), signed-out/forbidden, success**,
  plus **submitting** for forms.
- Use theme tokens and shared widgets. Touch targets ≥ 48dp. Works at 360dp wide and at 200% text size.
- Use the fixture UUIDs from `docs/contracts/mobile-contracts.md` in fakes and tests.
- Label AI results as **preliminary**. Show the expert reply as a separate section.
- One `test/` file for each new `lib/` file, in the mirrored path.

**Never**
- Never put a hex colour, font size or raw padding number in a screen. Use the tokens.
- Never call the AI service or any `/internal/` URL from the app.
- Never log tokens, passwords, phone numbers, symptoms or photos.
- Never retry a POST/PUT blindly. Use the same idempotency key, and GET the current state first.
- Never decide the user's role in the app. The role comes from `GET /me`.
- Never add a package to `pubspec.yaml` without Henok's OK.
- Never build out-of-scope features: OTP, SMS, offline sync, payments, chat.
  OS push for expert replies is in scope through CR-004 (`docs/features/notifications.md`);
  the backend also texts farmers without a push device (CR-005). The app sends no SMS itself.
  Self-registration (A02–A05) is built by the auth owner (Habib); do not change it without him.
  `docs/design/screens/README.md` lists designs that are out of scope.
- Never invent test results, approvals, CR numbers or evidence.

---

## 5. Connecting to the backend (one gateway, five service URLs)

The app calls five backend services through **one** address: the backend's nginx gateway on
port **8080** (backend CR-016), which routes by path. All five base URLs point at the gateway;
the five keys stay so a deployment can still split services. Never call `ai-assessment` (3003);
the gateway does not route it. Each base URL already ends in `/v1`; do not add it again.

`config/dev.json` (copy from `config/dev.example.json`; it is git-ignored):

```json
{
  "APP_ENV": "dev",
  "USE_MOCKS": "true",
  "AUTH_BASE_URL": "http://10.0.2.2:8080/v1",
  "CROP_BASE_URL": "http://10.0.2.2:8080/v1",
  "REVIEW_BASE_URL": "http://10.0.2.2:8080/v1",
  "NOTIFICATION_BASE_URL": "http://10.0.2.2:8080/v1",
  "REPORT_BASE_URL": "http://10.0.2.2:8080/v1"
}
```

| Service (behind the gateway) | Key | Service port | Paths (after `/v1`) |
|---|---|---|---|
| auth | `AUTH_BASE_URL` | 3001 | `/auth/*`, `/me` |
| crop-reporting | `CROP_BASE_URL` | 3002 | `/cases*`, `/crops`, `/admin-areas` |
| expert-review | `REVIEW_BASE_URL` | 3004 | `/worker/referrals*` |
| notifications | `NOTIFICATION_BASE_URL` | 3005 | `/notifications*` |
| report-management | `REPORT_BASE_URL` | 3006 | `/worker/reports*` |

| Where the app runs | Host to use in every URL |
|---|---|
| Android emulator | `10.0.2.2` |
| Phone on USB (easiest) | `127.0.0.1`, after `adb reverse tcp:8080 tcp:8080` |
| Phone on Wi-Fi | your PC's LAN IP; start the backend with `GATEWAY_BIND=0.0.0.0` and allow port 8080 in the firewall |
| Release build | the approved HTTPS URLs; HTTP and mocks are rejected |

---

## 6. Commands (run from the repo root)

```bash
flutter pub get
dart format lib test
flutter analyze                      # must show: No issues found!
flutter test                         # must show: All tests passed!
flutter run --dart-define-from-file=config/dev.json
flutter run --dart-define-from-file=config/dev.json --dart-define=USE_MOCKS=true
```

The work is **done** only when `flutter analyze` and `flutter test` pass and the screen was
checked on a device or emulator. Report the real output, not "should pass".

---

## 7. More detail (read when the skill tells you to)

- `docs/CONTRIBUTING.md`: branches, commits, PR rules
- `docs/development/parallel-development.md`: ownership and handoffs
- `docs/development/testing-and-handover.md`: tests and acceptance IDs
- `docs/features/`: one guide per area (authentication, crop-reporting, ai-assessment, expert-review, notifications, report-management)
- `docs/PRODUCT.md`, `docs/DESIGN.md`: product and visual design

Order of authority: **this file → `.agents/skills/*` → `docs/` → Superpowers skills**.
If two of them disagree, stop and ask the owner; do not pick silently.
