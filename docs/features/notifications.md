# Notifications feature guide

**Owner:** Dureti  
**Traceability:** FR-09 | N01–N02 | TC-07, TC-08  
**Code ownership:** `lib/features/` → `notifications/`  
**Branch:** `feature/notifications`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Own farmer inbox, badge and deep link. Do not add FCM, SMS, email or client-side event publishing. Backend consumes WorkerReplied and deduplicates notifications.

Route: `/notifications`; navigation target `/cases/:id`. Dependencies: Habib's session, Henok's case route and farmer shell; Eyobed's real reply event flow.

1. Agree notification DTO (id, caseId, message, readAt, createdAt) and list/read API with backend owner. Fake unread/read/empty/error and missing-case scenarios using shared case ID.
2. Implement repository and provider for list, unread count and mark read. Use complete list or server unread count if paginated. Do not invent counts or modify another account's state.
3. Build inbox rows, timestamp, unread indicator, loading/empty/error and pull-to-refresh. Expose badge widget/provider to Henok. Refresh after login, app resume (debounce 5 seconds), inbox entry and manual refresh. No background polling in course scope.
4. Mark read through authenticated endpoint, refresh badge on success and open original authorized case; handle deleted/unavailable case gracefully. Clear inbox state on account switch/logout; ignore late response from previous session.
5. Verify real worker reply arrives after refresh, repeated backend event does not create duplicate (server test), correct farmer only, mark-read persists and navigation uses same case. Test farmer B denial and stale session response.

Done: real inbox and badge work, backend deduplication verified, safe same-case navigation, independent PR merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
