# FarmWise — ADIP Mobile Technical Reference

Single Flutter application serving both **farmers** and **extension workers** against the six-service [FarmWise Backend](https://github.com/adip-org/adip-backend). Role routing is driven strictly by `GET /v1/me`.

> For a quick overview and setup guide, see the root [README.md](../README.md).  
> Authoritative rules: [AGENTS.md](../AGENTS.md) → `.agents/skills/*` → [docs/](README.md).

---

## 1. Architecture & Layering Rules

```text
Screen / Widget → Riverpod Provider → Repository Interface → Http* (Dio) or Fake* (USE_MOCKS=true)
```

- Screens never call Dio directly.
- Every feature repository ships **both** `Http*` and `Fake*` implementations switched by `USE_MOCKS=true`.
- Private data providers watch `activeUserProvider` so logout, session expiry (`401`), and account switches drop cached cases, queues, photo bytes, notifications, and report exports.
- Release builds reject `USE_MOCKS=true` and non-HTTPS base URLs (`AppConfig._assertSafeForRelease()`).
- Mobile never calls the internal `ai-assessment` service (`:3003`) or any `/internal/*` route.

---

## 2. Actual Repository Layout

The Flutter app lives at the **repository root** (not `src/mobile/`).

```text
adip_mobile/
├── android/                  # Kotlin MainActivity (report_export & photo_picker channels)
├── ios/ linux/ macos/ web/ windows/
├── assets/
│   ├── brand/                # Logo marks, posters, sign_in_loop.mp4
│   └── fonts/                # Outfit (400/500/600) + OFL.txt
├── docs/
│   ├── contracts/            # mobile-contracts.md
│   ├── design/               # design-conventions, ui-standards, screen artboards
│   ├── development/          # parallel-development, testing-and-handover
│   ├── features/             # Per-feature developer guides
│   ├── DESIGN.md
│   ├── PRODUCT.md
│   └── TECHNICAL.md
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart          # MaterialApp.router, locale, delegates, mock banner
│   │   ├── router.dart       # GoRouter + redirectFor() guard
│   │   └── theme/            # fw_colors, fw_typography, fw_spacing, fw_radius, fw_theme
│   ├── core/
│   │   ├── camera_hardware/  # Android / Windows / Web-unsupported abstraction
│   │   ├── config/           # AppConfig (5 service URLs + USE_MOCKS)
│   │   ├── image_processing/ # CropImageOptimizer + conditional IO/Web native ops
│   │   ├── l10n/             # localeProvider (en, am, om)
│   │   ├── network/          # dio_factory, app_failure, error_mapper
│   │   ├── storage/          # token_storage, onboarding_store, locale_store
│   │   └── widgets/          # Shared fw_* design system components
│   ├── features/
│   │   ├── account/          # F06–F09 / E05–E08 profile, password, woreda, language
│   │   ├── auth/             # A00–A05, L00, O1–O3
│   │   ├── case_history/     # F03 My cases, F04 Case details
│   │   ├── crop_reporting/   # F02 New report, photo picker/optimizer, Fake+Http repo
│   │   ├── expert_dashboard/ # E01 Expert home
│   │   ├── expert_review/    # E02 Referral queue, E03 Review & reply
│   │   ├── farmer_dashboard/ # F01 Farmer home
│   │   ├── notifications/    # F05 Inbox & unread badge
│   │   └── report_management/# E04 KPI summary, filters, Excel export & share
│   └── l10n/
│       ├── app_en.arb        # Template (419 keys)
│       ├── app_am.arb        # Amharic (419 keys)
│       ├── app_om.arb        # Afan Oromo (419 keys)
│       ├── app_localizations*.dart
│       └── om_fallback_localizations.dart
├── native/                   # Optional native image ops
├── test/                     # Unit & widget tests mirroring lib/
├── l10n.yaml
├── pubspec.yaml
├── pubspec.lock
├── LICENSE
└── README.md
```

---

## 3. Navigation & Screen Map (`lib/app/router.dart`)

| Route | Screen | Role / Guard |
| --- | --- | --- |
| `/` | `StartupScreen` (A00) | Checks stored token & first-launch flags |
| `/language` | `LanguageScreen` (L00) | First launch only before onboarding |
| `/onboarding` | `OnboardingScreen` (O1–O3) | First launch only after language selection |
| `/login` | `LoginScreen` (A01) | Signed out |
| `/register`, `/register/farmer`, `/register/worker`, `/register/worker/invite`, `/register/pending` | Sign-up flow (A02, A03, A05) | Signed out |
| `/welcome` | `FarmerReadyScreen` (A04) | Just-registered farmer |
| `/farmer/home` | `FarmerHomeScreen` (F01) | Farmer |
| `/cases`, `/cases/new`, `/cases/:id` | `MyCasesScreen` (F03), `NewReportScreen` (F02), `CaseDetailScreen` (F04) | Farmer |
| `/notifications` | `NotificationsScreen` (F05) | Farmer |
| `/account` | `AccountScreen` (F06–F09) | Farmer |
| `/expert/home` | `ExpertHomeScreen` (E01) | Extension worker |
| `/expert/referrals`, `/expert/referrals/:id` | `ReferralQueueScreen` (E02), `ReferralReplyScreen` (E03) | Extension worker |
| `/expert/reports` | `ReportsScreen` (E04) | Extension worker |
| `/expert/account` | `AccountScreen` (E05–E08) | Extension worker |

---

## 4. Service Endpoints & Configuration

Five `--dart-define` URLs (all ending in `/v1`). Locally they all point at the
backend nginx gateway on port `8080` (backend CR-016), which routes by path to
auth (3001), crop-reporting (3002), expert-review (3004), notifications (3005)
and report-management (3006). Phone on USB: `adb reverse tcp:8080 tcp:8080`.

| Dart Define | Service | Android Emulator | Local Web / Desktop / USB phone |
| --- | ---: | --- | --- |
| `AUTH_BASE_URL` | `3001` | `http://10.0.2.2:8080/v1` | `http://127.0.0.1:8080/v1` |
| `CROP_BASE_URL` | `3002` | `http://10.0.2.2:8080/v1` | `http://127.0.0.1:8080/v1` |
| `REVIEW_BASE_URL` | `3004` | `http://10.0.2.2:8080/v1` | `http://127.0.0.1:8080/v1` |
| `NOTIFICATION_BASE_URL` | `3005` | `http://10.0.2.2:8080/v1` | `http://127.0.0.1:8080/v1` |
| `REPORT_BASE_URL` | `3006` | `http://10.0.2.2:8080/v1` | `http://127.0.0.1:8080/v1` |
| `USE_MOCKS` | — | `true` or `false` | `true` or `false` |

Store local real-backend values in `config/dev.json` (gitignored) and launch with `--dart-define-from-file=config/dev.json`.

---

## 5. Localization (`en`, `am`, `om`)

- Uses **`flutter_localizations` + `intl` (`flutter gen-l10n`)** with ARB files in `lib/l10n/` (`app_en.arb`, `app_am.arb`, `app_om.arb` — **419 keys each**).
- Runtime locale is stored in `FlutterSecureStorage` (`fw.locale`) via `LocaleStore` and exposed by `localeProvider`.
- Because Flutter's built-in Material/Cupertino/Widgets delegates cover Amharic (`am`) but **not** Afan Oromo (`om`), [om_fallback_localizations.dart](../lib/l10n/om_fallback_localizations.dart) provides English framework-chrome fallback delegates for `om` while rendering all FarmWise copy in Afan Oromo.
- After editing any `.arb` file, run `flutter gen-l10n`.

---

## 6. Design System & Quality Rules

- **Light theme only**; tokens live exclusively in `lib/app/theme/` (`FwColors`, `FwTypography`, `FwSpacing`, `FwRadius`, `FwTheme`). No raw hex colors or `fontSize:` literals outside `lib/app/theme/`.
- **Typography:** `Outfit` (400/500/600; 600 wordmark only, 500 headings), fallback `Noto Sans Ethiopic`.
- **Touch & accessibility:** ≥48dp targets, 360dp width & 200% text scaling, never indicate status by color alone.
- **Safety:** Preliminary AI feedback is always clearly labeled and separated from expert replies. Do not add E03-correct / "Correct AI feedback" without an approved CR.
- **Idempotency & errors:** Never retry POST/PUT blindly; reuse `Idempotency-Key` and reconcile with GET on conflict/unavailable.

---

## 7. Ownership

| Owner | Paths / Features |
| --- | --- |
| Habib | `features/auth/`, `features/account/`, `core/storage/` |
| Henok | `app/`, `core/` (`config`, `network`, `widgets`), `farmer_dashboard/`, `crop_reporting/`, `case_history/` |
| Daniel | AI presentation guidance, CI, Android build |
| Eyobed | `expert_dashboard/`, `expert_review/`, report integration |
| Dureti | `notifications/` |
| Robel (+Eyobed) | `report_management/` |

---

## 8. Commands & Known Limitations

```bash
flutter pub get
flutter gen-l10n
dart format lib test
flutter analyze
flutter test

# Mock mode (no backend needed)
flutter run --dart-define=USE_MOCKS=true

# Real backend via local config/dev.json
flutter run --dart-define-from-file=config/dev.json
```

**Known items remaining on `develop`:** configure real Android `applicationId` and release keystore in `android/app/build.gradle.kts`, add `.github/workflows/` mobile CI, add `integration_test/` against real backend, bundle `Noto Sans Ethiopic` locally in `assets/fonts/` for offline Android devices, and extract `lib/features/ai_assessment/` if desired.
