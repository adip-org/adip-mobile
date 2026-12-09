# Expert Review feature guide

**Owner:** Eyobed  
**Traceability:** FR-05, FR-06 | E01–E02 | TC-05, TC-06, TC-08  
**Code ownership:** `lib/features/` → `expert_dashboard/, expert_review/`  
**Branch:** `feature/expert-review`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Own expert home, queue and review/reply flow. Coordinate project management and actual SCD report integration; do not take over teammates' files.

Routes: `/expert/home`, `/expert/referrals`, `/expert/referrals/:id`. Dependencies: Habib's role/session, Henok's authorized case/photo detail, Daniel's result widget, Dureti's backend event handoff, Robel's report summary widget.

1. Agree referral summary/detail, reason, review action and reply payload with backend contract. Create fake referrals for assigned woreda A, empty queue, forbidden detail and answered case. Use reference fixture case/referral IDs.
2. Build dashboard with pending/answered/average response summary from report interface (do not duplicate report queries); add navigation to queue and reports. Build queue with loading, empty, error and refresh.
3. Build detail: protected image, symptoms, preliminary AI section, reason for referral and current status. Implement allowed review actions (confirm/correct, request clearer photo, advice) and validate reply text/optional correction per contract.
4. Implement real list/detail/reply repository; submit once, disable duplicate taps, reconcile referral detail after timeout using agreed idempotency. Display saved reply/status from server and refresh queue; do not directly create a notification from Flutter. WorkerReplied is emitted by backend after durable save.
5. Test wrong role/woreda denial against real server, empty queue, invalid reply, retry/repeated action, correct case update. Pair with Dureti on end-to-end reply/inbox and Robel on real summary/report integration. Keep your own commits and contribution evidence.

Done: expert can review only authorized cases, save a reply once, correct farmer receives notification through backend, dashboard data is real, independent PR merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
