# Mobile integration and mock contracts

**Status: proposed mobile development contract, not verified backend implementation.** Root README section 4 defines proposed session, error, retry and photo decisions. Backend OpenAPI/event contract is authoritative once approved. Use this page to agree interfaces, not to redefine server behavior unilaterally.

## 1. API surface

All public routes have `/v1` in the configured base URL; do not duplicate it. Locally all five base URLs point at the backend nginx gateway (port 8080, backend CR-016), which routes by path to auth 3001, crop 3002, review 3004, notification 3005 and report 3006. AI 3003 is internal only and is never routed by the gateway. Flutter never accesses PostgreSQL, internal endpoints or AI keys. Use shared Dio factory and authenticated service adapters.

| Service | Method and path relative to base | Owner |
|---|---|---|
| Auth | POST /auth/login/password; POST /auth/logout; GET /me | Habib |
| Auth (account, F06–F09 / E05–E08) | GET /me/profile; PATCH /me/profile; POST /me/password (backend contract v0.3.0) | Habib |
| Crop | GET /admin-areas; GET /crops; PUT /cases/{caseId}; POST /cases/{caseId}/photos; GET /cases; GET /cases/{caseId}; POST /cases/{caseId}/refer | Henok |
| Crop | Authorized photo retrieval route (exact path to confirm) | Henok |
| Review | GET /worker/referrals; GET /worker/referrals/{referralId}; POST /worker/referrals/{referralId}/reply | Eyobed |
| Notification | GET /notifications; POST /notifications/{notificationId}/read; PUT /notifications/device-tokens; DELETE /notifications/device-tokens/{token} (CR-004) | Dureti |
| Report | GET /worker/reports/cases; GET /worker/reports/summary; GET /worker/reports/export | Robel + Eyobed |

## 2. Shared proposed client interface

Agree DTO names/fields and provider signatures during the shared foundation PR. This table defines a minimum semantic interface for mock adapters, not required exact Dart class names. Use a typed repository boundary and Riverpod override. Use the same UI/provider for real and fake modes.

| Client repository | Operations / output |
|---|---|
| AuthRepository | login(phone,password), currentUser(), logout(); session, user ID, role, area context |
| AccountRepository | profile(), updateProfile(changes), changePassword(current,new); own account only. Wrong current password is 400 `fieldErrors.currentPassword`, never 401 |
| CropRepository | lookup areas/crops, saveCase(caseId,input), uploadPhoto(caseId,file,key), listCases(), caseDetail(id), refer(id,key) |
| Assessment presentation | accepts case assessment snapshot; no network repository to AI |
| ReviewRepository | listReferrals(filters), detail(referralId), reply(referralId,input,key) |
| NotificationRepository | listNotifications(), markRead(id), registerDeviceToken(token, platform), unregisterDeviceToken(token) |
| ReportRepository | listCases(filters), summary(filters), exportXlsx(filters) returns bytes |

A single session provider publishes initializing/signed-out/authenticated state with user ID and role, or safe error. Avoid logging credentials or tokens. Shared AppFailure categories: validation, unauthorized, forbidden, notFound, conflict, tooLarge, unsupportedMedia, rateLimited, unavailable, unknown. Keep server request ID when available. API owners must agree exact DTO field casing, pagination, photo field name, success status and response envelope; fixtures below are illustrative only.

## 3. Shared mock scenarios

Use synthetic aliases farmer-a, farmer-b, expert-a, expert-b with separate demo woredas A/B. No actual login credentials in docs; Habib supplies them privately for the local seed database. Example UUIDs for fixtures (not actual database IDs):

| Entity | Example UUID |
|---|---|
| farmer-a | 00000000-0000-4000-8000-000000000001 |
| farmer-b | 00000000-0000-4000-8000-000000000002 |
| expert-a | 00000000-0000-4000-8000-000000000003 |
| expert-b | 00000000-0000-4000-8000-000000000004 |
| woreda-a | 00000000-0000-4000-8000-000000000011 |
| woreda-b | 00000000-0000-4000-8000-000000000012 |
| case-a | 00000000-0000-4000-8000-000000000021 |
| referral-a | 00000000-0000-4000-8000-000000000031 |
| notification-a | 00000000-0000-4000-8000-000000000041 |

Suggested case-detail mock after a worker reply (wire names provisional; adapt after contract review; no private photo URL):

```json
{
  "id": "00000000-0000-4000-8000-000000000021",
  "cropName": "Maize",
  "symptoms": "Synthetic sample leaf spots",
  "status": "answered",
  "assessment": {"label": null, "confidence": null, "reason": "uncertain"},
  "workerReply": {"action": "advise", "message": "Demo reply: request field inspection."}
}
```

Suggested inbox mock (same case ID):

```json
{
  "id": "00000000-0000-4000-8000-000000000041",
  "caseId": "00000000-0000-4000-8000-000000000021",
  "message": "Your crop report has received a reply.",
  "readAt": null,
  "createdAt": "2026-12-09T10:00:00Z"
}
```

Create fixture variants for saved/submitted pending assessment, assessed with preliminary label and nullable confidence, referred because uncertain/unsupported/provider failure, answered, empty list, 401/403, 409, invalid photo and timeout. Do not invent real provider labels or store private data. Use the root README error envelope for fake failures.

## 4. Mock mechanics

From the actual Flutter app directory, use `flutter run --dart-define=USE_MOCKS=true` after Henok implements the mock provider selection. Supply `--dart-define-from-file=config/dev.json` if the app requires the remaining configuration. Mock mode selects fake repositories, never fake screens; it must not perform real calls. Display a visible mock indicator. Simulate deterministic asynchronous loading and failures, not random data. Widget tests can override repositories directly. Mock mode and HTTP must be rejected in release configuration. Use `USE_MOCKS=false` with approved test service URLs for integration.

Store sanitized reference fixtures in repository `tests/fixtures/<approved-contract-version>/`, and place test-loadable fixtures under the Flutter app's `test/fixtures/` if necessary with a provenance link. Do not ship test fixture assets in production. Keep identifiers aligned across features; use a reviewed common fixture set rather than six incompatible datasets.

## 5. Contract review and switching to real API

Before real integration, each owner confirms exact endpoint/payload shape, response status and errors, role/ownership, pagination, date semantics, and relevant idempotency. Confirm the root README's proposed 60-minute access-only token, 5 MiB JPEG/PNG and 1600 px longest edge, client case UUID, stable mutation keys and allowed case transitions. Handle authenticated 401 once via session provider, no blind retry of mutations, no direct role overrides. Verify actual server case state after ambiguous save/upload/reply. No offline queue.

Record for each service: canonical contract path/link, approved revision, compatible backend SHA, reviewer, test evidence link and differences resolved. Until recorded, mock behavior remains provisional. Update docs and fixture versions through a reviewed PR when contracts change; do not overwrite older baseline records. No backend files are changed by this package.
