# Ai Assessment feature guide

**Owner:** Daniel  
**Traceability:** FR-03, FR-04 | AI01–AI02 | TC-03, TC-04  
**Code ownership:** `lib/features/` → `ai_assessment/`  
**Branch:** `feature/ai-assessment`

Read [parallel development](../development/parallel-development.md), [UI standards](../design/ui-standards.md), [mobile contracts](../contracts/mobile-contracts.md) and [testing/handover](../development/testing-and-handover.md) first. Paths are relative to the actual Flutter app root. All API DTO and behavior details remain subject to the approved backend contract.

## Implementation sequence

Frontend scope is presentation only: AI service port 3003 is internal; never add direct AI URL, SDK or provider key to Flutter. The backend implementation and provider evaluation are separate responsibilities.

Host routes: farmer `/cases/:id` and expert referral detail. Dependencies: Henok's case snapshot and Eyobed's referral detail. Agree a public assessment widget and view model; host owners wire it into their screens.

1. Agree available label, nullable confidence, assessment status and referral reason fields. Confirm units/format of confidence with provider/contract owner rather than assume percent. Use mock snapshots for pending, clear preliminary result, uncertain, unsupported and provider unavailable.
2. Build a reusable preliminary assessment section with clear wording, unavailable reason and pending state. Never label it a confirmed diagnosis. Show confidence only when actually available and meaning agreed.
3. Make the widget accept a typed snapshot (no direct fetch); expose any user action callback to host, not an independent referral endpoint. Keep expert reply in separate host section.
4. Pair with Henok and Eyobed to integrate the widget and refresh saved case status; no indefinite spinner or hardcoded real diagnosis. Verify actual supported and uncertain sample through the real backend.
5. Test nullable/missing values, loading and all failure/referral scenarios; document actual provider result in backend evidence, not mock. Hand off widget signature and required DTO fields.

Done: both host screens show consistent preliminary results from approved case/referral APIs, failure states clear, no direct AI calls, real sample verified and independent PR merged.

## Send for review

- PR link, actual task and CI identifiers, contract revision and compatible backend SHA.
- Screenshots for success, empty/loading/error and applicable validation states; mark mock vs real.
- Unit/widget tests, actual integration results or stated blockers; shared-interface handoff and limitations.
- Updated configuration item path/version/status information for CM/CSA. Follow root CONTRIBUTING.md for commit and review rules.
