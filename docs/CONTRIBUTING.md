# Contributing to ADIP Flutter

This document applies only to the Flutter repository. Follow [README.md](README.md) for setup, architecture, feature responsibilities, proposed interface contracts and testing. The original SCM Plan and shared project baseline process remain governing references.

## 1. Ownership and shared files

| Contributor | Feature responsibility |
|---|---|
| Habib | Login, session provider, secure storage and authentication integration |
| Henok | Flutter foundation, farmer dashboard, crop submission and case history |
| Daniel | Preliminary AI result presentation and interface integration |
| Eyobed | Expert dashboard, referral queue, reply screens, assessed report integration and project coordination |
| Dureti | Notifications, badge, read state and case navigation |
| Robel | Report management and Excel export; SCM contribution, with Eyobed responsible for assessed SCD integration |

Coordinate edits to `app/router.dart`, `app/theme.dart`, shared API clients, DTOs, `pubspec.yaml`, `pubspec.lock` and CI workflows with the relevant technical lead. Use the approved backend contracts; propose changes instead of silently changing client expectations. Preserve authorship and do not claim work by another contributor.

## 2. Branch rules

| Branch | Purpose |
|---|---|
| `main` | Approved stable snapshots and releases |
| `develop` | Integrated and independently reviewed development |
| `feature/<feature>` | Planned implementation, e.g. `feature/expert-review` |
| `bugfix/CR-xxx` | Approved configuration change request |
| `hotfix/<name>` | Authorized emergency correction from main; reconcile with develop |

Branch from the latest develop for normal work. No direct development pushes to main or develop, no force pushes to shared branches, no moving baseline tags. If protection cannot be enforced by GitHub, follow the same approved manual review process; do not claim enforcement exists. Emergency changes follow the original SCM Plan, including the retroactive CR within 48 hours.

```bash
git status
git switch develop
git pull --ff-only
git switch -c feature/expert-review
```

If you already have a feature branch, switch to it instead of creating it again. Synchronize with develop before requesting review, coordinate shared-file conflicts, and never discard another developer's changes.

## 3. Commit rules

Use Conventional Commits:

```text
type(scope): imperative summary [CR-xxx if applicable]

Task: actual task ID
CI: applicable configuration item ID(s)
Reason: concise explanation where needed
Tests: actual test command/result or not run with reason
```

The CR suffix is omitted for normal initial implementation. Include a complete `ADIP-CR-xxx` reference in the body or PR when applicable. Use the existing CI register; do not invent identifiers. Include a task and CI reference in the commit body or PR so changes are traceable. For commits affecting multiple CIs, list the relevant IDs in the body/PR.

| Type | Example subject |
|---|---|
| feat | `feat(auth): add role-based login` |
| fix | `fix(crop): preserve case ID during retry` |
| docs | `docs(mobile): document local environment setup` |
| refactor | `refactor(network): centralize error mapping` |
| test | `test(review): verify unauthorized route handling` |
| chore | `chore(deps): update locked mobile dependencies` |
| build | `build(android): configure release signing` |
| ci | `ci(mobile): run Flutter analysis and tests` |
| perf | `perf(crop): reduce image upload size` |
| style | `style(ui): format shared input widgets` |

Illustrative approved-CR subject: `fix(notifications): avoid duplicate inbox entries [CR-001]`. Use this only if a real CR with that ID exists; do not create artificial defects for assessment.

Write a short imperative summary (aim for 72 characters or fewer), use lower-case type and scope, and omit a trailing period. One logical change per commit. Commit dependency manifest and lockfile together. Keep generated binaries, secrets and unrelated formatting out of feature commits. Each contributor makes meaningful commits under their own account. Do not manufacture commit history or backdate evidence.

Before pushing, from the Flutter app directory run:

```bash
dart format lib test integration_test
flutter analyze
flutter test
```

If `integration_test` has not been created, omit it from the format command until it exists. Run relevant device/contract integration tests too. Return to the repository root, stage only intended paths, inspect the staged diff and commit. Example:

```bash
git status
git add src/mobile/lib/features/expert_review src/mobile/test
git diff --cached
git commit -m "feat(review): add referral queue screen"
git push -u origin feature/expert-review
```

Adjust paths to the actual checkout. Report failing or unrun checks accurately; do not mark a PR ready if blocking tests fail.

## 4. Pull request workflow

1. Open a feature-to-develop PR and link the Trello task. Link the GitHub issue for formal CRs.
2. Include the affected CIs, contract revision, backend PR/SHA, screenshots and actual verification results.
3. Request at least one independent reviewer who is not the author. Henok reviews shared Flutter foundations; Daniel verifies CI; Eyobed coordinates merges. If GitHub does not enforce reviews, record the approval manually before merging.
4. Resolve comments, rerun affected tests and request renewed approval after material changes. The authorized merger checks the approval and applicable checks; a merger may be the independent reviewer, but authors cannot approve their own work.
5. Merge only approved, verified changes. Update Trello, link the merge commit, update the CI register through the Configuration Manager/CSA workflow, and delete feature branches only after needed evidence is captured.

Copy the following body into the PR, or save it as `.github/pull_request_template.md` in the mobile repository:

```markdown
## Summary
- What changed and why:
- Task ID / Trello link:
- Affected CI IDs:
- Approved CR ID / issue link (if applicable):

## Integration
- Backend contract revision and compatible commit:
- Related backend PRs:
- Shared files or dependency changes:
- Mock or real backend mode:

## Verification
- Format / analyze result:
- Unit and widget test result:
- Integration test result, device and environment:
- Screenshots or recording (synthetic data only):
- Known limitations / checks not run and reason:

## Review checklist
- [ ] Feature scope and route/role behavior verified
- [ ] No secrets, real personal data, private photos or signing files
- [ ] Contract, error and retry behavior reviewed as applicable
- [ ] Dependencies and lockfile updated together if changed
- [ ] Tests and evidence accurately recorded
- [ ] CI register / CR links updated as applicable
- [ ] Independent review requested
```

Only check items actually completed. Approval of a PR is not approval of a project baseline.

## 5. Definition of done and configuration records

A mobile feature is complete when the relevant screens, loading/empty/error states, role handling, API integration, tests, independent review and linked evidence are verified. A mock implementation is a development milestone, not real integration. A cross-repository feature is complete only when the compatible backend implementation and client integration both pass the required verification.

Maintain the current app version and exact compatible backend SHA. Record changes to CI versions, statuses and paths. The project uses synchronized BL1, BL2 and BL3 across both repositories; BL3 is an additional final baseline. The baseline records and release notes must identify both exact commits, actual approval and evidence. Do not tag an unapproved snapshot or move an existing tag. Publish v1.0 and v1.1 as required by SCM; attach verified APKs to release pages rather than committing binaries.