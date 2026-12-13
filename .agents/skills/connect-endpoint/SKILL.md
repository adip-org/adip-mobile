---
name: connect-endpoint
description: Use when the app must call a backend endpoint, or when adding a model, repository, fake repository or provider. Builds the contract-first data layer (model → interface → fake + real → provider) with the project's error, retry and idempotency rules.
---

# Connect an endpoint

The order is always: **contract → model → interface → fake → real → provider → tests.**

## Step 0: Find the contract (never guess field names)

1. Find the endpoint in the backend contract:
   `adip-backend/docs/contracts/openapi.draft.yaml` (or the table in `docs/contracts/mobile-contracts.md`).
2. Write down: method, path (after `/v1`), request body, response DTO, required headers
   (`Authorization`, `Idempotency-Key`), role, and error codes.
3. If the contract is missing or unclear, **stop** and ask the endpoint's owner.
   Do not invent fields. Contract changes need the backend owner's agreement.

Use the base URL of the owning service (`AUTH_BASE_URL`, `CROP_BASE_URL`, … see `AGENTS.md` §5).

## Step 1: Model

`lib/features/<feature>/data/models/<name>.dart`. Shared models (case, user, lookup) live in
`lib/core/models/` and need review by the contract owner.

- Field names exactly as in the contract (camelCase).
- Nullable in the contract = nullable in Dart (`String?`). Do not default nulls to fake values.
- Dates: parse ISO UTC strings to `DateTime` (UTC); convert to local time only in the UI.
- Enums (status, outcome, role, action): Dart `enum` plus an `unknown` value for safety.
- Test first: `test/.../models/<name>_test.dart` parses a fixture JSON and checks every field.

## Step 2: Repository interface

`lib/features/<feature>/data/repositories/<name>_repository.dart`

```dart
abstract interface class CaseRepository {
  Future<CasePage> listCases({String? cursor, int limit = 20});
  Future<CaseDetail> getCase(String caseId);
  Future<CaseDetail> saveCase(String caseId, CaseInput input);           // PUT, same caseId on retry
  Future<CaseDetail> uploadPhoto(String caseId, File photo, {required String idempotencyKey});
}
```

Errors are thrown as `AppFailure` (from `lib/core/network/`), never as `DioException`.

## Step 3: Fake repository (do this before the real one)

`fake_<name>_repository.dart`:
- Uses the fixture UUIDs in `docs/contracts/mobile-contracts.md` (farmer-a `…0001`, case-a `…0021`, …).
- Has named constructors for each scenario: `.empty()`, `.withCases()`, `.failing(AppFailure.unavailable())`, etc.
- Waits a little (`Future.delayed(const Duration(milliseconds: 300))`) so loading states show.
- Same answers every run (no random data).

## Step 4: Real repository

`http_<name>_repository.dart`, using the shared Dio from `lib/core/network/`:

- Use the Dio client for the owning service; paths are relative (`/cases/$caseId`) and the base URL already ends in `/v1`.
- Timeouts: connect 10 s, normal 30 s, photo upload 90 s.
- Map HTTP errors with the shared mapper. What each status means for the app:

  | Status | App behaviour |
  |---|---|
  | 400 | show `fieldErrors` under the fields |
  | 401 | shared session provider signs out **once**; never retry |
  | 403 / 404 | "not available" state; do not reveal more |
  | 409 | GET the current state and show it (conflict / already done) |
  | 413 / 415 | photo too large / wrong type message |
  | 429 / 503 | "try again" with retry button |
  | other / no network | generic error + retry; **do not sign out** |

- POST photo / refer / reply: send an `Idempotency-Key` header. Create the key **once** per
  user action and reuse it on retry.
- `PUT /cases/{caseId}`: the app creates the case UUID **once** (uuid v4) and reuses it on retry.
- GET may retry at most 2 times with backoff. Never auto-retry POST/PUT; after a timeout, GET first.
- Never log the body, token, phone, symptoms or photo.

## Step 5: Provider and mock switch

```dart
final caseRepositoryProvider = Provider<CaseRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMocks ? FakeCaseRepository.withCases() : HttpCaseRepository(ref.watch(dioProvider));
});
```

## Step 6: Tests

- Model parsing test (Step 1).
- Real repository test with a mocked Dio adapter: success, 401, 409, 503, timeout → right `AppFailure`.
- Check the idempotency key is the same on retry.
- `flutter test` and `flutter analyze` pass.

## Step 7: Try it against the real backend

Start the backend (see the backend `AGENTS.md`), set `USE_MOCKS` to `false` in `config/dev.json`, run the app, and
do the action once. Write in the PR: backend commit SHA, contract revision, result.
"Mock-ready" is not "integrated" (see `docs/development/parallel-development.md` §6).

## Done checklist

- [ ] Fields match the contract exactly; nullable stays nullable
- [ ] Interface + fake + real + provider; screens only see the interface
- [ ] Errors mapped per the table; 401 not retried; no blind POST/PUT retry
- [ ] Idempotency key / case UUID created once and reused
- [ ] Tests pass (paste output); real-backend check recorded or marked "not run" with reason
