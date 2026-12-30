# FarmWise Handoff Implementation Plan (29 December 2026)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Finish the work in flight (load more, onboarding Skip, push/SMS pull requests, submission READMEs), then work through Eyobed's remaining-features list one reviewed slice at a time.

**Architecture:** Two repositories. `adip-mobile` (this repo, Flutter, one app for the `farmer` and `extension_worker` roles) and `adip-backend` (`..\backend`, six NestJS services on ports 3001–3006 with one PostgreSQL). App data flows screen → Riverpod provider → repository interface → Dio. Each repository has an HTTP and a fake version (`USE_MOCKS=true`). Services talk over REST; internal routes (`/v1/internal/*`) need `X-Service-Token` and a caller allowlist.

**Tech Stack:** Flutter 3.50 / Dart, Riverpod 3, Dio, GoRouter, flutter_test; NestJS 11 / TypeScript, `pg` with plain parameterized SQL, Jest + Supertest, Docker Compose, PostgreSQL 17.

**Spec:** The feature list comes from Eyobed (pasted in the session on 29 Dec 2026, reproduced in "Backlog" below). Product rules: `docs/PRODUCT.md`, `AGENTS.md` (this repo) and `..\backend\AGENTS.md`. API contract: `..\backend\docs\contracts\openapi.draft.yaml`. Course brief: `C:\Users\owner\Downloads\Documents\SCD_Group_Project_Assignment_5th_Year (2) (2).pdf`.

## Global Constraints

- Read `AGENTS.md` in each repo before touching it. If anything here disagrees with `AGENTS.md`, `AGENTS.md` wins.
- Screens never call Dio. Every repository has an HTTP and a fake implementation with the same interface.
- Every data screen has loading, empty, error (with retry), signed-out/forbidden and success states, plus submitting for forms.
- No hex colours, font sizes or raw padding numbers in screens. Use `lib/app/theme/` tokens (`FwColors`, `FwSpacing`, `FwRadius`). Touch targets ≥ 48 dp (`FwSpacing.touchTarget`).
- All user text goes in `lib/l10n/app_en.arb`, `app_am.arb`, `app_om.arb`, then `flutter gen-l10n`. Amharic and Afaan Oromo text written by an AI must be flagged for native-speaker review in the PR.
- One test file for every new `lib/` file, at the mirrored path under `test/`.
- Never log tokens, passwords, phone numbers, symptoms or photos.
- Never retry a POST/PUT blindly: same idempotency key, GET the current state first.
- The role comes from `GET /me`. The app never decides it.
- Never add a package to `pubspec.yaml` (or `package.json` in backend) without Henok's OK. Ask the user.
- Out of scope unless a change request (CR) brings it in: OTP, offline sync, payments, chat. SMS is server-side only (CR-005).
- Backend: controller → service → repository; parameterized SQL only; never edit an applied migration; new migrations are new files with CRLF line endings (the migration runner hashes raw bytes, and the repo uses `core.autocrlf=true`).
- Any API change: update `..\backend\docs\contracts\openapi.draft.yaml` and bump `info.version`.
- New scope → write a CR file in `..\backend\docs\scm\changes\CR-00N-<slug>.md` (copy the shape of a `CR-003-*.md` file on `develop`, or `CR-004-push-notifications.md` on `feature/push-notifications`) and add a row to `change-log.md`. Leave the CCB decision table empty. Never invent approvals, CR numbers, test results or task IDs. CR-004 and CR-005 are already used on the unmerged push branch, so the next free number is **CR-006**, even on `develop`.
- Git: branch from `develop`, one branch per feature. Commit only when the user asks. Commits are unsigned: `git -c commit.gpgsign=false commit ...` (never change git config). Use `gh` for pull requests. Never push or open a PR unless the user asks.
- Prettier/ESLint `--fix` in backend rewrites CRLF files to LF. After running them, restore files whose only change is line endings: `git diff --ignore-cr-at-eol --name-only` lists the real changes; `git checkout -- <file>` the rest one path at a time.
- The user's terminal is PowerShell. Commands you give the user to run must be PowerShell syntax (`foreach ($p in 3001,3002,3004,3005,3006) { adb reverse tcp:$p tcp:$p }`).
- "Done" for app work = `dart format lib test` clean, `flutter analyze` → `No issues found!`, `flutter test` → `All tests passed!`, and a check on a device or emulator. Report the real output.

## Review Focus

- **Load more after a refresh or sign-out:** a page that arrives after the list was refreshed, or after another user signed in, must be dropped, not appended (generation counter). Pin with a test that refreshes while `loadMore` is pending.
- **Duplicate items across pages:** a case or notification that moved between pages must appear once (dedupe by `id`).
- **Load more failure:** the loaded items stay on screen and the button turns into retry text; no full-screen error.
- **Filter with more pages:** a filter that matches nothing in the loaded items must still show the Load more button, not the empty state, while `nextCursor` is set.
- **Account switch:** no data, token or push registration from user A may be visible to user B (pattern already used by `InboxController._generation` and the push `SignOutHooks`).

---

## Current state (verified 29 Dec 2026)

| Repo | Branch | State |
|---|---|---|
| mobile | `feature/push-notifications` | Commit `8ed4600`, OS push (CR-004). Not pushed. analyze clean, 228 tests pass, debug APK builds. |
| backend | `feature/push-notifications` | Commit `30bd949`, FCM push + AfroMessage SMS fallback (CR-004, CR-005), contract 0.4.0. Not pushed. Lint clean; auth + notifications e2e 82/82 pass. |
| mobile | `feature/gap-list` (from `develop` `1ce91ba`) | **Uncommitted** work: onboarding Skip (done, tests pass) and load more (code done, tests missing). `flutter analyze` clean. |
| backend | `develop` (`429240f`) | Clean. Unit tests 131/131 pass. Known e2e failures: `crop-reporting/test/cases.e2e-spec.ts` (`permission denied for table mutation_keys`) and `expert-review/test/referrals.e2e-spec.ts` (timeouts). Services crash on `ECONNRESET` because no `pool.on('error')` handler exists. |

Uncommitted files on `feature/gap-list` that must **not** be committed (stray output from building the push branch): `macos/Flutter/GeneratedPluginRegistrant.swift`, `windows/flutter/generated_plugin_registrant.cc`. Restore them with `git checkout -- <file>` before committing.

Also delivered outside the repos (do not redo): the SCD project documentation in `C:\Users\owner\Downloads\Documents\FarmWise_SCD_Project_Documentation.docx` (+ `.pdf`, `FarmWise_Component_Diagram.png`). Its generator is in the session scratchpad and is not durable.

### Local run notes

- Backend: Docker Desktop must be running. `docker compose up -d postgres` (port 5433), then `npm run migrate` / services as in `..\backend\README.md`. e2e: `npx jest --config ./jest-e2e.json apps/<service>`.
- Phone: Samsung SM-A042F, id `R8YTB134LLJ`. Debug mode is too slow; use `flutter run --profile -d R8YTB134LLJ --dart-define-from-file=config/dev.json`. Re-run `adb reverse` for 3001, 3002, 3004, 3005, 3006 after every cable reconnect. Do not poll the phone repeatedly; the user stopped that once.
- Mock mode: add `--dart-define=USE_MOCKS=true`. The fake repositories now page with an offset cursor (`'20'`, `'40'`, …), so Load more is visible in mock mode once a list has more than 20 items.

---

## Phase A: finish `feature/gap-list` (mobile)

### Task A1: Tests for load more, then commit

The production code is written. Add the missing tests (one test file per new lib file, plus provider tests), make sure they would fail without the code, then commit.

**Files:**
- Already modified: `lib/core/widgets/fw_load_more.dart` (new), `lib/features/crop_reporting/presentation/providers/crop_providers.dart` (`FarmerCasesController.loadMore`, `hasMore`, `pageSize = 20`), `lib/features/notifications/presentation/providers/inbox_provider.dart` (`InboxController.loadMore`), `lib/features/expert_review/presentation/providers/referral_queue_provider.dart` (`ReferralQueueController.loadMore`), the three screens, three fake repositories, ARB keys `listLoadMore`, `listLoadMoreError`.
- Create: `test/core/widgets/fw_load_more_test.dart`
- Create provider tests at the mirrored paths (these folders do not exist yet on this branch): `test/features/crop_reporting/presentation/providers/crop_providers_test.dart`, `test/features/notifications/presentation/providers/inbox_provider_test.dart`, `test/features/expert_review/presentation/providers/referral_queue_provider_test.dart`. Reuse `test/helpers/fake_auth.dart` (`authOverrides`, `ScriptedAuthRepository`, `farmerA`, `expertA`, `testConfig`). Existing tests that already wire these providers and are good templates: `test/features/notifications/unread_badge_test.dart`, `test/features/expert_review/presentation/screens/referral_reply_screen_test.dart`, `test/features/auth/presentation/providers/session_private_data_test.dart`.

**Interfaces (already in code):**
- `FwLoadMore({required Future<void> Function() onLoadMore, required String label, required String errorLabel})`, `FwLoadMore.buttonKey = Key('fw-load-more')`. Throwing from `onLoadMore` shows `errorLabel` above the button.
- `FarmerCasesController.hasMore → bool`, `Future<void> loadMore()` (throws on failure, keeps items).
- `InboxController.loadMore()`, `ReferralQueueController.loadMore()` (same contract; cursor lives in `page.nextCursor`).

- [ ] **Step 1:** Widget tests for `FwLoadMore`: tap → spinner while pending → label back on success; a throwing callback → `errorLabel` visible and button enabled; a second tap while loading does not call the callback twice.
- [ ] **Step 2:** Provider tests for each controller with a scripted repository returning page 1 (`nextCursor: '20'`) and page 2 (`nextCursor: null`): items appended in order; `hasMore`/`nextCursor` becomes false/null; a duplicate `id` on page 2 appears once; a throwing page 2 leaves page 1 in state and rethrows; `refresh()` while page 2 is pending → late page dropped.
- [ ] **Step 3:** Screen test for F03 (`MyCasesScreen`): with 21 fake cases, the Load more button is visible, tapping it shows case 21; with the "Answered" filter matching none of the loaded items and `hasMore` true, the button shows and the filtered-empty card does not.
- [ ] **Step 4:** Temporarily break one `loadMore` (return early) and confirm the new tests fail; restore.
- [ ] **Step 5:** `dart format lib test`, `flutter analyze`, `flutter test` → all pass. Restore the two stray plugin-registrant files.
- [ ] **Step 6:** Device check in mock mode (Load more visible on F05 if fake data has > 20 items; otherwise state that it was checked only in tests).
- [ ] **Step 7:** Ask the user before committing. Commit message: `feat(lists): load more for cases, notifications and referrals; onboarding Skip opens sign-in`.

### Task A2: Onboarding Skip (done, verify only)

`OnboardingScreen` Skip now calls `_finish(Routes.login)` (marks onboarding seen, opens A01). Tests in `test/features/auth/presentation/screens/onboarding_flow_test.dart` pass (8/8). Nothing to build; include it in the A1 commit.

---

## Phase B: open the push/SMS pull requests (both repos) — only when the user says so

### Task B1: Push and open PRs

- [ ] **Step 1:** Ask the user. Eyobed's brief said "Do not push"; the user must lift that.
- [ ] **Step 2:** `git -C ..\backend push -u origin feature/push-notifications`, same for mobile. `gh pr create --base develop` in each. PR body: what changed, the CR numbers, real test output, and the open items below. End with the attribution lines the session requires.
- [ ] **Step 3:** Open items to list in both PR bodies: Firebase project not yet configured (user adds `FIREBASE_*` to `config/dev.json` and `FCM_SERVICE_ACCOUNT_FILE` to backend `.env`); AfroMessage request shape taken from the public SDK `github.com/abduselam1/afromessage` (Bearer key, `POST https://api.afromessage.com/api/send`, `acknowledge` field) and must be confirmed with one live message; new packages need Henok's OK; am/om strings need native review; CCB decisions for CR-004/CR-005 are empty.

---

## Phase C: course deliverable 2 (source repository)

### Task C1: Submission-ready READMEs (both repos)

**Files:** Modify `README.md` (mobile, currently the default Flutter template) and `..\backend\README.md` (starts with "proposed development conventions … live code not inspected", which reads as unfinished).

- [ ] **Step 1:** Mobile README: what the app is (both roles), prerequisites (Flutter 3.50, Android SDK 37 compile), `config/dev.json` from `config/dev.example.json`, run commands (mock and real), test commands, folder layout pointer to `AGENTS.md`, link to the backend repo.
- [ ] **Step 2:** Backend README: replace the status paragraph with a short project summary; a "Quick start" section: copy `.env.example` → `.env`, `docker compose up --build -d`, health URLs for ports 3001–3006; test commands (unit vs e2e); contracts location; link to the docs index. Keep the long technical sections below.
- [ ] **Step 3:** Run every command you wrote in the README on this machine and paste nothing you did not run.
- [ ] **Step 4:** Tell the user both repos are **private**; the instructor needs access (collaborator invite or public repo). That decision is the user's; do not change visibility.

### Task C2 (optional, needs the user's go-ahead): run e2e in CI

Add a `postgres:17-alpine` service and an e2e job to `..\backend\.github\workflows\ci.yml` (migrate, then `npx jest --config ./jest-e2e.json`). First fix the two failing suites with `superpowers:systematic-debugging` (start with the `mutation_keys` GRANT in `database/migrations`, add a new migration rather than editing an applied one). Also add `pool.on('error', …)` logging (code only) in the shared database module so `ECONNRESET` no longer kills services.

---

## Phase D: remaining-features backlog (Eyobed's list)

Each item below is its own slice: branch `feature/<slug>` from `develop`, a short spec first (`superpowers:brainstorming` → write `docs/superpowers/specs/YYYY-MM-DD-<slug>.md`), then its own detailed plan with `superpowers:writing-plans`, then TDD. The notes say what is already known so the spec starts from facts. Do them in this order; stop and ask the user where a row says **Ask**.

### Section 1 (inside v1 scope)

| # | Item | Known facts / where to start | Needs |
|---|---|---|---|
| D1 | Search and filter in F03 (My cases) and E02 (referral queue) | F03 already has status chips (all / waiting / answered) in `my_cases_screen.dart`; E02 has pending/answered tabs. No `q` parameter exists on `GET /cases` or `GET /worker/referrals`. Simplest slice: client-side search by crop name over loaded items, combined with load more. Server-side search needs a contract change + CR. | **Ask** client-side vs server-side |
| D2 | Photo resubmission after `request_clearer_photo` | Worker reply types live in expert-review (`apps/expert-review/src/worker`). Find what crop-reporting does to the case status on a `request_clearer_photo` reply (`internal-crop.controller.ts` `events/worker-replied`) and whether `POST /cases/{id}/photos` accepts a second photo in that status. Likely a backend change (new status transition + re-referral) and a CR. | Backend + mobile, CR |
| D3 | Edit / delete a submitted report | `PATCH /cases/{caseId}` exists (check which fields and statuses it allows in `crop.service.ts`). No delete route exists. Rule to propose: farmer may edit symptoms or delete only before an extension worker opens the referral. Delete must also cancel the referral in expert-review (new internal route). | Backend + mobile, CR |
| D4 | Offline draft in F02 (New report) | "Offline sync" is out of scope, but a local, unsent draft is not sync. Needs local storage; check whether `shared_preferences` or similar is already in `pubspec.yaml` before proposing a package. Photo must stay in app storage, never logged. | **Ask** (package / scope) |
| D5 | AI result detail tips | AI result is shown on the case detail screen (`case_history/presentation/screens/case_detail_screen.dart`, owner Daniel for `ai_assessment`). Tips must be labelled preliminary and kept apart from the expert reply. Decide whether tips come from the AI response (backend `ai-assessment` change) or static per-label text in ARB. | **Ask** source of tips |

### Section 2 (excluded from v1 — each needs its own CR before code)

| # | Item | Known facts / where to start |
|---|---|---|
| D6 | E03 correct the AI assessment | Worker reply already has a "correct" path idea in the proposal; check `docs/design/screens/` for E03 and the reply DTO in expert-review. |
| D7 | Forgot / reset password with OTP | SMS via AfroMessage is the team decision. AfroMessage has `GET /api/challenge` (send code: `to`, `len`, `t`, `ttl`, `sender`, `from`) and `GET /api/verify` (`to`, `code`, `vc`), same Bearer key as CR-005. Rate-limit per phone and per IP; never reveal whether a phone is registered. Owner: Habib (auth). |
| D8 | Admin dashboard / worker approval UI | Workers register as `pending_approval` with a single-use invite code (`apps/auth/src/registration/registration.service.ts`). There is no admin role yet; adding one touches roles everywhere. **Ask** whether a web page or an app role is wanted. |
| D9 | Chat | Explicitly out of scope in `AGENTS.md`. **Ask** before any work. |
| D10 | Multiple photos per case | `POST /cases/{id}/photos` exists; check the one-photo limit in crop-reporting and the AI call (one photo per assessment). |
| D11 | Camera polish and photo zoom | Mobile-only. Zoom on case detail (`InteractiveViewer`) needs no package. |
| D12 | SMS / e-mail / WhatsApp alerts | SMS done server-side (CR-005, branch `feature/push-notifications`). E-mail/WhatsApp: **Ask**. |
| D13 | Account deletion / data export | Touches every service's data. Needs a design for deleting photos, cases, referrals and notifications, or anonymising them for reports. |
| D14 | E04 charts | Report summary already returns `pending`, `answered`, `averageReplySeconds` (`apps/report-management/src/reports`). Charts need a chart package (**Ask** Henok) or a simple bar built from tokens. |

---

## Ownership reminder

| Owner | Owns |
|---|---|
| Habib (the user) | `features/auth/`, `features/account/`, `core/storage/`, login UI, design |
| Henok | `app/`, `core/` (network, config, widgets), `pubspec.yaml`, farmer features |
| Daniel | `features/ai_assessment/`, CI, Android build |
| Eyobed | `features/expert_dashboard/`, `features/expert_review/` |
| Dureti | `features/notifications/` |
| Robel + Eyobed | `features/report_management/` |

The user has authorised work across these folders for this backlog, but every PR description must name the owners whose folders it touches so they can review.
