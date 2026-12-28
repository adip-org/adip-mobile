# FarmWise screen designs (HTML export)

Exported from the FarmWise design project on 2026-12-09 (Habib, UI design).
Each `*.dc.html` file is **one artboard**: a 390 × 844 phone frame written as plain
HTML with inline styles. Read the markup to get layout, copy, spacing and colours.
The design tool's viewer runtime is not included, so the pages may not render
in a browser; that does not matter for building the Flutter screen.

- Colours in the markup are the `docs/DESIGN.md` tokens (for example `#00774A` = Field).
  In Flutter, **use the token names from `lib/app/theme/`, never the hex values.**
- Sizes in the markup are logical pixels; use them as dp.
- Copy (text) in the markup is the approved copy. Put it in the ARB strings file.
- `href="X.dc.html"` links show where a tap navigates.

## Screen index

| ID | Route | Role | Base file | State variants |
|---|---|---|---|---|
| A00 | startup (splash) | any | `Main` | `A00-retry` (session check failed) |
| A01 | `/login` | signed out | `A01` | `A01-error` (wrong password), `A01-expired` |
| A02 | `/register` | signed out | `A02` | – |
| A03 | `/register/farmer`, `/register/worker` | signed out | `A03` | `A03-worker` |
| A04 | `/welcome` | farmer (just registered) | `A04` | – |
| A05 | `/register/pending` | signed out | `A05` | – |
| O1–O3 | `/onboarding` | signed out, first launch only | `O1`, `O2`, `O3` | – |
| F01 | `/farmer/home` | farmer | `F01` | `F01-new`, `F01-signout` |
| F02 | `/cases/new` | farmer | `F02` | `F02-filled`, `F02-errors`, `F02-picker`, `F02-saving` |
| F03 | `/cases` | farmer | `F03` | `F03-empty` |
| F04 | `/cases/:id` | farmer | `F04` | `F04-pending`, `F04-ai`, `F04-referred`, `F04-answered`, `F04-failed`, `F04-unavailable` |
| F05 | `/notifications` | farmer | `F05` | `F05-empty`, `F05-read` |
| E01 | `/expert/home` | extension_worker | `E01` | `E01-after` |
| E02 | `/expert/referrals` | extension_worker | `E02` | `E02-empty` |
| E03 | `/expert/referrals/:id` | extension_worker | `E03` | `E03-filled`, `E03-sent`, ⚠ `E03-correct`, ⚠ `E03-corrected` |
| E04 | `/expert/reports` | extension_worker | `E04` | `E04-empty`, `E04-filter`, `E04-ready` |
| F06 | `/account` | farmer | `F06` | `F06-signout` |
| F07–F09 | sheets on `/account` | farmer | `F07` (edit profile), `F08` (change password), `F09` (language) | – |
| E05 | `/expert/account` | extension_worker | `E05` | `E05-signout` |
| E06–E08 | sheets on `/expert/account` | extension_worker | `E06` (edit profile), `E07` (change password), `E08` (language) | – |

## ⚠ Do not build these without an approved change request

- **E03-correct / E03-corrected ("Correct AI feedback")**: the reply contract
  allows only `advise` and `request_clearer_photo`; there is no "correct the AI"
  action in the API.

Every screen still needs **all** states from `docs/design/ui-standards.md` §3,
even when the export has no artboard for a state (for example loading).

## Account and profile (F06–F09, E05–E08)

Exported 2026-12-28 from the FarmWise mobile screens bundle. Backed by the auth service
`GET/PATCH /me/profile` and `POST /me/password` (backend contract v0.3.0). Farmers may change
name, phone and woreda; extension workers name and phone only (staff ID and woreda are set by
the office: `npm run auth:approve -- <phone> <staffId>`). The language sheet lists all three app
languages (the artboard shows two) and is stored on the device, not the account.

## Self-registration (A02–A05)

Built on `feature/auth` by the auth owner (Habib). It changes the spec (v0.4 says seeded
accounts only), so it needs an approved change request before it is merged. Farmers are
active at once; extension workers wait for approval (`npm run auth:approve` in the backend).

## Onboarding (O1–O3)

Built on `feature/auth`. Shown once per device before sign-in (flag `fw.onboardingSeen` in
secure storage). The O2 card shows "Example result" instead of an AI label: the app must
never display an invented diagnosis. Card colours `forestRaised`, `forestLine`, `mistMuted`,
`mistSoft` come from the artboards and still need adding to `docs/DESIGN.md`.
