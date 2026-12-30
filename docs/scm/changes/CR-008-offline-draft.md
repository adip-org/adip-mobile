# CR-008 — Local unsent draft for F02 New report (D4)

| Field | Entry |
| --- | --- |
| CR ID | CR-008 |
| Date recorded | 29 December 2026 |
| Requester | Eyobed Demissie (remaining-features list, item D4) |
| Severity | Medium. Losing a half-written report (photo + symptoms) on a flat battery or app kill means starting again in the field. |
| Affected repositories | `adip-mobile` only (no backend or contract change) |

## Change

"Offline sync" is out of v1 scope, but a **local, unsent draft** is not
sync: F02 would save the in-progress report on the device (woreda, crop,
symptoms, photo copied into app storage, and the existing idempotency
keys), restore it when F02 is reopened, and clear it on submit, discard,
or sign-out. Nothing uploads automatically.

This PR contains the specification only
(`docs/superpowers/specs/2026-12-29-offline-draft.md`). No code and no new
package: `pubspec.yaml` on `develop` has no `shared_preferences`,
`path_provider`, or other general local-storage package, and
`flutter_secure_storage` (token/locale store) is not suitable for photo
bytes. Adding a package needs Henok's OK per `AGENTS.md`.

## Reason

Farmers may lose connectivity, battery, or the app process between taking
the photo and submitting. A local draft protects that work without
bringing offline sync, background upload, or any server change into v1.

## Impact

- Requirements: D4. Offline sync, queued upload, and multiple drafts stay
  out of scope.
- Interfaces: none. No API or contract change; submit reuses the existing
  endpoints and idempotency keys.
- Data: one draft per account on-device only; photo stays in app storage,
  never logged; cleared on submit/discard/sign-out.
- Tests: none in this docs-only PR. The spec lists the mirrored tests the
  implementation must add.
- Owners to review: Henok (`pubspec.yaml`, farmer features — package
  decision), Habib (`core/storage/`).

## Evidence in Git

| Repository | Branch | What it contains |
| --- | --- | --- |
| adip-mobile | `feature/offline-draft` | This CR and the D4 specification; no code |

Note: CR files normally live in `adip-backend/docs/scm/changes/` with a
`change-log.md` row. This slice was mobile-only, so mirror this file
there (and add the log row) when the team accepts CR-008.

## Implementation status

Specification on `feature/offline-draft`. Not merged. Blocked on Henok's
package decision before code.

## Verification

Recorded in the pull request description, including what was not run
(no Flutter/Dart in the authoring environment; docs-only change).

## CCB decision

| Field | Entry |
| --- | --- |
| Decision | |
| Date | |
| Members present | |
| Conditions | |
