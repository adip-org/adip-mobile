# FarmWise — ADIP Mobile

FarmWise is a **Flutter** mobile (and web-capable) application for Ethiopian farmers and agricultural extension workers. Farmers report crop problems with a photo to receive preliminary AI feedback and expert advice; extension workers review assigned-woreda referrals, reply, and export reports. Powered by the [FarmWise Backend (NestJS)](https://github.com/adip-org/adip-backend).

> Read [AGENTS.md](AGENTS.md) before changing anything — it is the authority on rules, ownership and commands. For architecture rules, routing, localization internals, theme tokens, and ownership, read [docs/TECHNICAL.md](docs/TECHNICAL.md).  
> Project documentation PDF: [FarmWise_SCD_Project_Documentation_Final.pdf](FarmWise_SCD_Project_Documentation_Final.pdf) (also in [docs/FarmWise_SCD_Project_Documentation_Final.pdf](docs/FarmWise_SCD_Project_Documentation_Final.pdf)).

## 🌐 Live Demo

- 🔗 [Mobile App / Web Demo](Coming%20soon) *(Coming soon)*
- 🔗 [Backend API Docs](Coming%20soon) *(Coming soon)*

---

## 🧰 Tech Stack

### 📱 Frontend (Mobile & Web)
- **Flutter** & **Dart** (`^3.12.2`)
- **Riverpod 3** (`flutter_riverpod`) for state management & session isolation
- **GoRouter 18** (`go_router`) for role-based navigation
- **Dio 5** (`dio`) with per-service clients, Bearer auth interceptor, and error mapping
- **Flutter Secure Storage** (`flutter_secure_storage`) for tokens, onboarding flag, and locale
- **Localization:** `flutter_localizations` + `intl` (`flutter gen-l10n`) — **English**, **አማርኛ (Amharic)**, and **Afaan Oromoo**
- **Camera & Media:** `camera`, `camera_windows`, Android native `photo_picker` channel, `video_player`, image resizing

---

## 📂 Project Structure

```text
adip_mobile/
├── android/                   # Android shell (photo_picker & report_export channels)
├── ios/ web/ windows/ linux/ macos/
├── assets/
│   ├── brand/                 # Logo marks, onboarding media, sign-in loop
│   └── fonts/                 # Outfit (400/500/600) + OFL.txt
├── docs/                      # TECHNICAL.md, DESIGN.md, PRODUCT.md, contracts, guides
├── lib/
│   ├── main.dart
│   ├── app/                   # app.dart, router.dart, theme/ tokens
│   ├── core/                  # config, network, storage, camera, image_processing, l10n, widgets
│   ├── features/
│   │   ├── account/           # F06–F09 & E05–E08 profile, password, woreda, language
│   │   ├── auth/              # A00–A05, L00 language picker, O1–O3 onboarding
│   │   ├── case_history/      # F03 My cases, F04 Case details
│   │   ├── crop_reporting/    # F02 New report, FakeCropRepository & HttpCropRepository
│   │   ├── expert_dashboard/  # E01 Expert home
│   │   ├── expert_review/     # E02 Referral queue, E03 Review & reply
│   │   ├── farmer_dashboard/  # F01 Farmer home
│   │   ├── notifications/     # F05 Inbox & unread badge
│   │   └── report_management/ # E04 Reports, filters, Excel export & share
│   └── l10n/                  # app_en.arb, app_am.arb, app_om.arb, om fallbacks
├── native/                    # Optional native image ops
├── test/                      # Unit & widget tests
├── l10n.yaml
├── pubspec.yaml
├── pubspec.lock
├── LICENSE
└── README.md
```

---

## ⚙️ Installation & Setup

### 🔧 Prerequisites

- **Flutter SDK** (Dart `^3.12.2`)
- **Android Studio / VS Code** with Flutter & Dart extensions
- Chrome (for web testing) or Android emulator / device
- Android compile SDK 37 (`compileSdk = 37` in `android/app/build.gradle.kts`); Java/Kotlin target version 17

### 💻 Running the App

```bash
git clone https://github.com/adip-org/adip-mobile.git
cd adip-mobile
git checkout develop

flutter pub get
flutter gen-l10n

# Option 1: Mock mode (no backend required)
flutter run --dart-define=USE_MOCKS=true

# Option 2: Real backend via local config/dev.json (gitignored)
flutter run --dart-define-from-file=config/dev.json

# Option 3: Web (Chrome / local web server)
flutter run -d chrome --web-port=8095 \
  --dart-define=USE_MOCKS=false \
  --dart-define=AUTH_BASE_URL=http://127.0.0.1:8080/v1 \
  --dart-define=CROP_BASE_URL=http://127.0.0.1:8080/v1 \
  --dart-define=REVIEW_BASE_URL=http://127.0.0.1:8080/v1 \
  --dart-define=NOTIFICATION_BASE_URL=http://127.0.0.1:8080/v1 \
  --dart-define=REPORT_BASE_URL=http://127.0.0.1:8080/v1
```

---

## 🔐 Configuration (`--dart-define`)

Start from the checked-in example (it points at the Android emulator host
`10.0.2.2`, with mocks on):

```bash
cp config/dev.example.json config/dev.json   # PowerShell: Copy-Item config/dev.example.json config/dev.json
```

`config/dev.json` is git-ignored — **never commit it**. Its full shape:

```json
{
  "APP_ENV": "dev",
  "USE_MOCKS": "true",
  "AUTH_BASE_URL": "http://10.0.2.2:8080/v1",
  "CROP_BASE_URL": "http://10.0.2.2:8080/v1",
  "REVIEW_BASE_URL": "http://10.0.2.2:8080/v1",
  "NOTIFICATION_BASE_URL": "http://10.0.2.2:8080/v1",
  "REPORT_BASE_URL": "http://10.0.2.2:8080/v1",
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_MESSAGING_SENDER_ID": ""
}
```

- The app reaches the five backend services through **one** address, the
  backend's nginx gateway on port **8080** (backend CR-016), which routes
  by path. All five base URLs point at it; the five keys stay so a
  deployment can still split services. ai-assessment is never routed and
  never called by the app. Each base URL already ends in `/v1`; do not add
  it again.
- For a phone on USB, use `127.0.0.1` as the host after
  `adb reverse tcp:8080 tcp:8080` (one port). For a phone on Wi-Fi, use the
  PC's LAN IP and start the backend with `GATEWAY_BIND=0.0.0.0`.
- Against the real backend, set `"USE_MOCKS": "false"` in `config/dev.json`
  and start the backend first (see the
  [backend README](https://github.com/adip-org/adip-backend)).
- The `FIREBASE_*` values enable OS push notifications for expert replies
  (CR-004); left empty, push is a no-op and the in-app inbox still works.
- Release builds reject `USE_MOCKS=true` and non-HTTPS URLs automatically.

---

## 🧪 Testing

```bash
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

---

## 🚀 Features

- 🌍 **Multilingual First Launch** — Language picker (`English`, `አማርኛ`, `Afaan Oromoo`) persisted on device, followed by 3-step onboarding and auth
- 🔐 **Role-Based Auth & Registration** — Sign in, session expiry recovery, farmer & invite-gated extension-worker registration
- 👤 **Account & Profile (`F06–F09`, `E05–E08`)** — View/edit profile, change password, assigned woreda path, runtime language switch, sign out
- 🌾 **Crop Reporting (`F01–F04`)** — Capture/select crop photo, submit with symptoms, track status, view preliminary AI feedback, request expert review
- 👨‍🌾 **Expert Review (`E01–E03`)** — Dashboard KPIs, woreda referral queue, photo + AI + referral reason view, reply with advice or request clearer photo
- 🔔 **Notifications (`F05`)** — Unread badge, inbox list, mark-as-read, deep link to the answered case, plus OS push notifications for expert replies (CR-004)
- 📊 **Reports & Excel Export (`E04`)** — Date/status filters, crop breakdown bars, paginated matching cases, `.xlsx` download & share

---

## 🔑 Core Functionalities

### 1. 🌍 Language Selection & Onboarding (`L00`, `O1–O3`)
- On first launch: `A00 Startup` → `LanguageScreen` (live preview across `en` / `am` / `om`) → `Onboarding` → `Login`.
- Subsequent launches skip directly to Login (or home if a valid session exists).

### 2. 👥 Authentication & Accounts (`A01–A05`, `F06–F09`, `E05–E08`)
- Phone (`+2519` / `+2517`) + password sign-in; server role routes farmers and extension workers to separate shells.
- Private caches (cases, queue, photos, inbox, reports, exports) are cleared on logout, `401` expiry, and account switch.

### 3. 🌾 Farmer Crop Reporting & Case History (`F01–F04`)
- Searchable region/zone/woreda and crop pickers, image optimization before upload, and `Idempotency-Key` safety.
- Clearly separates **preliminary AI feedback** from authoritative **extension worker replies**.

### 4. 👨‍🌾 Expert Review & Reporting (`E01–E04`)
- Shared `FwExpertBottomNav` across Home, Review, and Reports.
- `E03` hides the reply form once answered and shows the saved reply; `E04` exports filtered woreda cases as Excel spreadsheets.

### 5. 🔔 Notifications (`F05`)
- Unread badge refreshes on sign-in, app resume, and mark-as-read; tapping an alert opens its linked case (`/cases/:id`).

*(Out of scope for current v1: OTP, email alerts, payments, offline sync, OAuth, and farmer–expert chat. SMS fallback for expert replies is server-side only, CR-005.)*

---

## 🧱 Technical Highlights

- **Dual Mode:** Every feature repository has both `Http*` and `Fake*` implementations behind `USE_MOCKS=true`.
- **Localization:** 423 keys across `app_en.arb`, `app_am.arb`, and `app_om.arb` with custom English Material/Cupertino/Widgets fallback delegates for `om`.
- **Design System:** Light theme only, `Outfit` typography, `FwColors` / `FwSpacing` / `FwRadius` tokens, ≥48dp touch targets, accessible status pills (never color alone).

---

## 📸 Screenshots

| First-Launch Language | Farmer Home | Expert Review (E03) |
| --- | --- | --- |
| *Coming soon* | *Coming soon* | *Coming soon* |

---

## 🛡️ License

This project is licensed under the [MIT License](./LICENSE).

---

## 👥 Team & Contributing

| Contributor | Area |
| --- | --- |
| **Habib** | `auth`, `account`, `core/storage` |
| **Henok** | `app/`, `core/`, `farmer_dashboard`, `crop_reporting`, `case_history` |
| **Daniel** | AI presentation guidance, CI, Android build |
| **Eyobed** | `expert_dashboard`, `expert_review`, report integration |
| **Dureti** | `notifications` |
| **Robel** | `report_management` |

See [docs/CONTRIBUTING.md](./docs/CONTRIBUTING.md) and [docs/TECHNICAL.md](./docs/TECHNICAL.md) before opening a pull request.

```bash
git clone https://github.com/adip-org/adip-mobile.git
git checkout develop
git checkout -b feature/feature-name
```

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev/)
- [Riverpod](https://riverpod.dev/)
- [GoRouter](https://pub.dev/packages/go_router)
- [Dio](https://pub.dev/packages/dio)
- [Outfit Font](https://fonts.google.com/specimen/Outfit)
