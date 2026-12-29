# ADIP frontend developer handbook

Start here after reading the repository [README](../README.md), [TECHNICAL.md](TECHNICAL.md), [CONTRIBUTING](CONTRIBUTING.md), and the project documentation PDF [FarmWise_SCD_Project_Documentation_Final.pdf](FarmWise_SCD_Project_Documentation_Final.pdf). This handbook supplements those files; it does not replace them or the backend's canonical OpenAPI. The course version uses one Flutter app for farmers and extension workers, not Next.js. All business authorization remains server-side.

## Read in order

1. [Parallel development and file ownership](development/parallel-development.md): prepare the shared shell and divide feature work.
2. [UI standards and navigation](design/ui-standards.md): use common layouts and route boundaries.
3. [API and mock integration](contracts/mobile-contracts.md): agree shared models and mock behavior before coding screens.
4. Your assigned feature guide below: implement in small, reviewable steps.
5. [Testing and handover](development/testing-and-handover.md): verify your feature and transition from mock to real API.

| Contributor | Assigned feature guide | Task IDs from existing plan |
|---|---|---|
| Habib | [Authentication](features/authentication.md) | A01–A02 |
| Henok | [Crop reporting, farmer home and history](features/crop-reporting.md) | C01–C02 |
| Daniel | [AI assessment presentation](features/ai-assessment.md) | AI01–AI02 |
| Eyobed | [Expert review and dashboard](features/expert-review.md) | E01–E02 |
| Dureti | [Notifications](features/notifications.md) | N01–N02 |
| Robel | [Reports](features/report-management.md) | R01–R02 |

Eyobed coordinates development and contributes actual SCD report integration; Robel is an SCM-only member. Preserve actual authorship. Verify this shared-code arrangement with the SCD instructor.

## Where to install

Extract the package at the **repository root**, alongside the existing README.md and CONTRIBUTING.md. Merge with existing docs; do not overwrite reviewed files without comparing. The supplied `.github/pull_request_template.md` is optional if a suitable existing template is present. The documented code path is `src/mobile/` (the directory containing `pubspec.yaml`); if the existing application lives at the root, substitute its real location. Do not create a second Flutter app.

No app source, packages, backend changes, seed passwords, credentials or generated APKs are included. All mock shapes are proposed illustrative contracts until backend owners confirm them. The exact SDK versions and backend compatibility SHA are recorded in the main README by the team.

## Source of truth

- Setup, token policy, retry/photo limits, Android permissions, security, signing and SCM rules: root README and CONTRIBUTING.
- Actual API payloads and status values: approved backend `docs/contracts/openapi.yaml` and relevant event contract. Record the contract revision and backend SHA in the mobile contract register.
- UI and feature folder boundaries: these handbook guides, subject to team review.
- Functional scope and task IDs: ADIP Reduced Requirements and Reuse Specification, FR-01–FR-09, TC-01–TC-12. The shared START_HERE guide governs synchronized baselines.

If sources conflict, raise a Trello blocker or GitHub issue and agree with the relevant owner before changing a shared contract. Never silently diverge from the server.
