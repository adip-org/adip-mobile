# Notifications feature guide

**Owner:** Dureti  
**Traceability:** FR-09 | N01–N02 | TC-07, TC-08  
**Code ownership:** `lib/features/` → `notifications/`  
**Branch:** `feature/notifications`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Own farmer inbox, badge and deep link. OS push through FCM was added by CR-004 (see "OS push" below). Do not add SMS, email or client-side event publishing. Backend consumes WorkerReplied and deduplicates notifications.

Route: `/notifications`; navigation target `/cases/:id`. Dependencies: Habib's session, Henok's case route and farmer shell; Eyobed's real reply event flow.

1. Agree notification DTO (id, caseId, message, readAt, createdAt) and list/read API with backend owner. Fake unread/read/empty/error and missing-case scenarios using shared case ID.
2. Implement repository and provider for list, unread count and mark read. Use complete list or server unread count if paginated. Do not invent counts or modify another account's state.
3. Build inbox rows, timestamp, unread indicator, loading/empty/error and pull-to-refresh. Expose badge widget/provider to Henok. Refresh after login, app resume (debounce 5 seconds), inbox entry and manual refresh. No background polling in course scope.
4. Mark read through authenticated endpoint, refresh badge on success and open original authorized case; handle deleted/unavailable case gracefully. Clear inbox state on account switch/logout; ignore late response from previous session.
5. Verify real worker reply arrives after refresh, repeated backend event does not create duplicate (server test), correct farmer only, mark-read persists and navigation uses same case. Test farmer B denial and stale session response.

Done: real inbox and badge work, backend deduplication verified, safe same-case navigation, independent PR merged.

## OS push (CR-004)

Expert replies also arrive as system notifications, even when the app is closed.

- Code: `data/push/` (`PushMessaging` → FCM, `LocalBanner` → flutter_local_notifications, no-op versions of both) and `presentation/providers/push_notification_service.dart`.
- Off by default. Push starts only when `USE_MOCKS=false` and the four Firebase values are in `config/dev.json` (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`). No `google-services.json` is needed; if a teammate adds one, keep it out of Git (`android/app/google-services.json` is ignored).
- Where the values come from: Firebase console → Project settings → General → your Android app (package `com.example.adip_mobile`): "App ID", "Web API key" (API key), "Project ID", and Cloud Messaging → "Sender ID". The backend needs the matching service account (`FCM_SERVICE_ACCOUNT_FILE` in its `.env`).
- Lifecycle: after a farmer signs in the app asks for notification permission (Android 13+; nothing breaks if denied) and sends the FCM token with `PUT /notifications/device-tokens`, again on token refresh. Sign-out first calls `DELETE /notifications/device-tokens/{token}`, then deletes the token at FCM, then clears the session. A 401 expiry or account switch deletes the token at FCM. Extension workers never register.
- States: foreground → a localized banner on the `expert_replies` channel and an inbox/badge refresh; background or terminated → the system notification; a tap → `/cases/:caseId` (opened after sign-in if the session is still restoring).
- Payload: only generic text and `{caseId, notificationId}`; the app shows its own ARB text and accepts only UUID ids.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
