# Report Management feature guide

**Owner:** Robel, with Eyobed responsible for assessed SCD integration  
**Traceability:** FR-08 | R01–R02 | TC-09, TC-08  
**Code ownership:** `lib/features/` → `report_management/`  
**Branch:** `feature/report-management`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Own worker report screen, date/status filters, summary widget and Excel download. Robel contributes SCM work; Eyobed must implement meaningful integration code and preserve real authorship for SCD. Agree nonoverlapping files and reviewer before work.

Route: `/expert/reports`; summary widget hosted by `/expert/home`. Dependencies: auth role/area and backend scoped report list/summary/export; Eyobed hosts summary.

1. Agree dateFrom/dateTo/status query semantics, ISO/zone/day boundaries, response fields, pagination and export content type with backend. Use one filter value object for all three operations. Create fake cases/summary and empty/error scenarios; make fixture metrics internally consistent.
2. Build report list and filter controls (valid date range, server status values, apply/reset). Build reusable summary widget for pending, answered and average reply time; handle zero answered safely, no fabricated values. Coordinate with Eyobed on widget inputs.
3. Implement real list and summary adapters using same filters. On filter change, prevent stale response from replacing new results. Use server-scoped data; no client role/area bypass.
4. Implement authenticated XLSX download returning bytes. Validate successful response/content, save to app-owned location and share via supported platform action. Never pass token in URL, write private report to gallery or retain it after account switch. Warn that explicitly shared files leave app control.
5. Test invalid range, empty data, error/download failure, list/summary/export agreement, Excel opens on device, expert B denied A's data. Eyobed implements actual host/report integration code and contributes its tests. Record individual commits and review.

Done: report and dashboard use real scoped data, filters/export match, downloaded XLSX verified, independent PR merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
