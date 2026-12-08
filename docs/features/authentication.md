# Authentication feature guide

**Owner:** Habib  
**Traceability:** FR-01 | A01–A02 | TC-01, TC-08  
**Code ownership:** `lib/features/` → `auth/`  
**Branch:** `feature/auth`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Shared login/session. Own `core/storage/` and coordinate network interceptor with Henok. Do not implement separate farmer/expert login systems.

Routes: `/login`; session and role guard integration. Dependencies: shared Dio factory, secure storage, auth service and `/me`.

1. Agree user/session DTO and login payload with backend owner. Build fake auth repository with farmer-a/expert-a and invalid/expired scenarios; mock credentials must not be real secrets.
2. Implement session provider states, secure token storage, startup session restore via `/me`, explicit unknown-role handling. Expose session interface to all other contributors.
3. Build phone/password fields, validation, submit progress, invalid-login feedback, keyboard handling and logout. Route by server role; do not trust a role picker.
4. Implement real login/logout/current-user adapter and coordinate bearer interceptor. Apply proposed 60-minute access-only JWT/no refresh until contract confirmed. Handle authenticated 401 once; network failures do not automatically log out. Clear protected state and private caches on logout/expiry/account switch.
5. Verify farmer and worker redirects, invalid credentials, expiry during request, offline/network error, logout, protected route handling and backend denial. Hand off provider name, session DTO and integration test results to every feature owner.

Done: both roles work against the real service, no token logging or persistent password storage, session cleanup verified, independent PR merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
