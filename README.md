# FarmWise Mobile (ADIP)

FarmWise is the Crop Health Reporting and Expert Review System built by the
ADIP team. This repository is the Flutter app: one app for two roles.

- **Farmers** (`farmer`) report sick crops with a photo and symptoms, get a
  preliminary AI assessment, and follow the case until an expert replies.
- **Extension workers** (`extension_worker`) review referred cases and reply
  to the farmer.

The role comes from the backend (`GET /me`); the app never decides it.
Sign-in is phone-number based. The app is localised in English, Amharic and
Afaan Oromo (`lib/l10n/`).

The backend is a separate repository:
[adip-org/adip-backend](https://github.com/adip-org/adip-backend) — six
NestJS services. This app talks to five of them (auth 3001, crop-reporting
3002, expert-review 3004, notifications 3005, report-management 3006);
ai-assessment (3003) is internal to the backend and is never called by the
app.

## Prerequisites

- Flutter 3.50 (the Dart SDK constraint in `pubspec.yaml` is `^3.12.2`)
- Android SDK / an Android emulator or device. The Android compile SDK
  follows Flutter's default (`compileSdk = flutter.compileSdkVersion` in
  `android/app/build.gradle.kts`); Java/Kotlin target version 17.

## Setup

```bash
flutter pub get
cp config/dev.example.json config/dev.json   # PowerShell: Copy-Item config/dev.example.json config/dev.json
```

`config/dev.json` is git-ignored and holds the per-service base URLs. The
example file points at the Android emulator host (`10.0.2.2`) with mocks on:

```json
{
  "APP_ENV": "dev",
  "USE_MOCKS": "true",
  "AUTH_BASE_URL": "http://10.0.2.2:3001/v1",
  "CROP_BASE_URL": "http://10.0.2.2:3002/v1",
  "REVIEW_BASE_URL": "http://10.0.2.2:3004/v1",
  "NOTIFICATION_BASE_URL": "http://10.0.2.2:3005/v1",
  "REPORT_BASE_URL": "http://10.0.2.2:3006/v1"
}
```

Each base URL already ends in `/v1`; do not add it again. For a phone on USB,
use `127.0.0.1` as the host after `adb reverse tcp:3001 tcp:3001` (repeat for
3002, 3004, 3005, 3006). For a phone on Wi-Fi, use the PC's LAN IP.

## Run

Mock mode (fake repositories with fixture data, no backend needed):

```bash
flutter run --dart-define-from-file=config/dev.json --dart-define=USE_MOCKS=true
```

Against the real backend (start it first — see the
[backend README](https://github.com/adip-org/adip-backend); set
`"USE_MOCKS": "false"` in `config/dev.json`):

```bash
flutter run --dart-define-from-file=config/dev.json
```

Every repository has an HTTP implementation (Dio) and a fake implementation
behind the same interface; `USE_MOCKS=true` picks the fake one. The screens
are the same in both modes.

## Test and check

```bash
dart format lib test
flutter analyze    # must show: No issues found!
flutter test       # must show: All tests passed!
```

## Layout

```text
lib/
  app/        app.dart, router.dart, theme/
  core/       config/, network/, storage/, models/, widgets/
  features/<feature>/
    data/models/         JSON <-> Dart
    data/repositories/   interface + http_ (Dio) + fake_ implementations
    presentation/providers/
    presentation/screens/
    presentation/widgets/
  l10n/       app_en.arb, app_am.arb, app_om.arb
test/         mirrors lib/ exactly
```

Data flows screen → Riverpod provider → repository interface → Dio; screens
never call Dio directly.

Read [AGENTS.md](AGENTS.md) before changing anything — it is the authority on
rules, ownership and commands. More detail: [docs/README.md](docs/README.md)
(documentation index), `docs/PRODUCT.md`, `docs/DESIGN.md`,
`docs/CONTRIBUTING.md`. The API contract lives in the backend repo at
`docs/contracts/openapi.draft.yaml`.
