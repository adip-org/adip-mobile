# D4 — Offline (unsent) draft in F02 New report: specification

Date: 29 December 2026. Slice D4 from Eyobed's remaining-features list.
Change request: CR-008 (`docs/scm/changes/CR-008-offline-draft.md` in this
repository; mirror it into `adip-backend/docs/scm/changes/` and its
`change-log.md` when the backend copy is made — this slice is mobile-only).
Status: **specification only, no code in this PR.** See "Why no code yet".

## Finding: no suitable local storage package is in the app

Checked `pubspec.yaml` on `develop` (`43f2524`):

- No `shared_preferences`, no `path_provider`, no Hive/Drift/SQLite.
- `flutter_secure_storage` **is** present, but it is the token/locale/
  onboarding store (`lib/core/storage/`, owner Habib). It is a key-value
  secret store, not a place for a crop photo: the F02 photo is held as
  in-memory bytes (`PhotoSelection.bytes`, up to 5 MiB) with no file path,
  and putting base64 photo bytes into secure storage would bloat the
  Keystore-backed store and still leave no photo file in app storage.
- Without `path_provider` (or an equivalent) the app has no supported way
  to resolve its own documents directory to copy the photo into.

Per `AGENTS.md` ("Never add a package to `pubspec.yaml` without Henok's
OK"), this PR does **not** add a package. **Henok's decision is needed:**
approve `shared_preferences` + `path_provider` (the conventional pair), or
name an alternative. Habib should also review because `core/storage/` is
his folder.

## Scope (what CR-008 would bring in)

A **local, unsent draft** only. This is not offline sync: nothing is
queued for automatic upload, no background retry, no server change, no
contract change. The farmer reopens F02, sees the draft restored, and
submits manually with the existing two-step flow.

## Design once the package decision is made

1. `ReportDraftStore` in `lib/core/storage/` (interface + real + in-memory
   fake for tests, same pattern as `TokenStorage`/`LocaleStore`), provided
   through Riverpod. Screens never touch storage or Dio directly:
   screen → provider (`NewReportController`) → draft store.
2. Draft contents: woreda/region/zone ids, crop id, symptoms text, the
   photo file name + MIME type, the draft photo's path **inside app
   storage** (copied there on pick/capture, never a gallery path), the
   existing `caseId`/`photoKey` idempotency keys (so a restored draft
   reuses them and a retried submit cannot create a duplicate case), and
   a saved-at timestamp. Never log symptoms, the photo, or its path.
3. One draft per signed-in account: the storage key includes the account
   id from the session, so user A's draft is never visible to user B.
   Clear the draft on sign-out, on successful submit, and when the farmer
   confirms Discard in the existing F02 discard dialog. A draft older
   than a team-agreed age (proposal: 14 days) is dropped on restore.
4. Restore: opening F02 with a saved draft restores the fields and shows
   a "Draft restored" banner with a Clear action (new en/am/om ARB keys;
   am/om flagged for native-speaker review). If the photo file is missing
   or fails `PhotoSelection.detectMime`/size validation, restore the text
   fields only and ask for the photo again — never submit a stale photo
   silently.
5. Save points: after photo pick/capture, crop/woreda selection, and
   symptoms edit (debounced). Saving must not block typing; a storage
   failure leaves the in-memory form untouched and is not shown as a
   submit error.
6. States: F02 keeps loading/empty/error/signed-out/submitting states;
   restore adds no new screen. Theme tokens only, 48 dp targets.

## Tests required with the implementation (mirrored paths)

- `test/core/storage/report_draft_store_test.dart` — save/restore/clear,
  per-account isolation, expiry, corrupt/missing photo handling.
- Provider tests for `NewReportController` restore + clear-on-submit,
  clear-on-discard, and idempotency-key reuse after restore.
- F02 widget test: restored banner, Clear empties the form.
- `dart format lib test`, `flutter analyze`, `flutter test`, and a device
  check (kill the app mid-report, reopen F02, draft restored; submit
  once, no duplicate case). Report the real output.

## Open questions for Henok / the team

- Package choice above (blocking).
- Draft expiry age, and whether the photo copy should be deleted with the
  draft even when the case was saved but the photo upload is still
  pending (`photoStillPending` flow) — proposal: keep it until the photo
  upload succeeds, then clear.
- Web build: file-path drafts are Android-first; web keeps the in-memory
  form only unless the team wants an IndexedDB draft.
