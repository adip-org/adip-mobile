# Crop Reporting feature guide

**Owner:** Henok  
**Traceability:** FR-02, FR-07; FR-03/04 integration | C01–C02 | TC-02, TC-04, TC-05, TC-08  
**Code ownership:** `lib/features/` → `farmer_dashboard/, crop_reporting/, case_history/`  
**Branch:** `feature/crop-reporting`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Own farmer home, new report, case history and detail. Coordinate shared theme/router and Daniel's result widget, Dureti's badge, Eyobed's reply display.

Routes: `/farmer/home`, `/cases`, `/cases/new`, `/cases/:id`. Dependencies: auth session, area/crop lookups, case/photo APIs and referral contract.

1. Define case summary/detail models and lookup types with backend owner; agree common case snapshot with Daniel/Eyobed. Create fake lists/details for empty, submitted, assessed, referred and answered cases.
2. Build farmer shell and history screens with loading/empty/error/refresh, then form with woreda/crop, symptoms, photo picker and preview. Use app-private temp files, no automatic gallery storage. Handle cancellation and denied permission.
3. Validate JPEG/PNG, proposed 5 MiB after processing and longest edge 1600 px; verify actual processed file and strip unnecessary metadata. Confirm limits against backend. Add upload progress and disable repeated submits.
4. Generate stable case UUID once per logical submission under agreed contract. Save case via PUT before multipart photo; check state after timeout, reuse agreed key, do not blindly retry. Preserve pending state while AI processes. Clear private data on cancellation/logout.
5. Embed Daniel's preliminary widget and separate worker reply in detail. Show manual referral only when allowed; refresh server status after action. Connect notification case deep link with Dureti.
6. Test valid/invalid file, picker cancel, save/upload ordering, retry, status variations, refresh, farmer B denied A's case and duplicate referral. Provide shared case widget/data interface and real evidence.

Done: actual report persists before AI, own case history refreshes, referral and detail work, no private photo cache leakage, reviewed PRs merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
