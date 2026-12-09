# Parallel development and file ownership

## 1. Shared foundation first (Henok coordinates; Habib provides session interface)

Review the existing scaffold, rather than regenerate it. From the repository root run `git status`, `git branch -a`, `git log -5 --oneline`; find the existing `pubspec.yaml`. From the Flutter app directory run `flutter pub get`, `flutter analyze`, `flutter test`. Record existing failures rather than hiding them. Agree the locked dependencies in the root README. Make a small `feature/mobile-foundation` PR, reviewed by another developer. Establish the following interfaces before other members integrate their screens:

| Shared path under lib/ | Owner / review | Handoff |
|---|---|---|
| app/app.dart, app/router.dart | Henok, coordinate with Habib and Eyobed | App shell, role guards, named route constants, feature entry points |
| app/theme.dart, core/widgets/ | Henok | Material 3 tokens, loading/empty/error states and common controls |
| core/config/, core/network/ | Henok + Habib | Validated service URLs, Dio client factory, bearer attachment, AppFailure mapping |
| core/storage/ | Habib | Secure token storage and account cleanup |
| features/auth/ | Habib | Shared session provider, resolved role, expiry/logout |
| core/models/ | Henok coordinates, relevant contract owner reviews | Only genuinely shared DTOs such as case summary, identity and lookup |
| pubspec.yaml, pubspec.lock | Henok | Single dependency update PR; no concurrent uncoordinated package additions |
| android/, config/, .github/workflows/ | Henok + Daniel | Build environment, debug network config, CI, signing |

Handoff: merge the minimal foundation into develop, share its SHA, command to launch mock mode and the agreed provider names with the team. If not yet merged, agree temporary interface stubs in a reviewed shared branch; avoid each member creating their own network layer or router. Feature tests can start against local fake repositories before the shell is ready.

## 2. Exclusive feature paths

| Owner | Owns under `lib/features/` | Feature branch | Integration boundary |
|---|---|---|---|
| Habib | auth/ | feature/auth | Exposes session; no dashboard business logic |
| Henok | farmer_dashboard/, crop_reporting/, case_history/ | feature/crop-reporting | Hosts case detail; embeds AI view and worker reply |
| Daniel | ai_assessment/ | feature/ai-assessment | Reusable result widget/view model; no direct AI HTTP call |
| Eyobed | expert_dashboard/, expert_review/ | feature/expert-review | Owns review workflow, hosts report summary widget |
| Dureti | notifications/ | feature/notifications | Exposes inbox, badge and case navigation |
| Robel + Eyobed | report_management/ | feature/report-management | Exposes report screen and shared summary widget; split work by file in Trello |

Mirror feature directories under app `test/`. Do not edit another feature's files directly without agreement. For shared integrations, agree a public widget/provider signature, then let the host feature owner wire it in or open a separately reviewed integration PR. Eyobed coordinates route and report integration; Robel contributes SCM work, not a falsely attributed SCD contribution.

## 3. Feature structure

```text
features/<feature>/
  data/
    models/                  # JSON mapping, feature DTOs
    datasources/             # real HTTP adapter if needed
    repositories/            # repository implementation and fake/test adapter
  domain/                    # feature-specific types and repository interface, if useful
  presentation/
    providers/               # Riverpod state and dependencies
    screens/                 # render and dispatch actions
    widgets/                 # reusable feature widgets
```

Create only the folders needed. A read-only AI display can use fewer folders. Keep API calls out of build methods and widget event handlers that bypass the provider; keep UI independent of Dio and choose real/fake repository via injection. Feature tests override repository providers. Do not duplicate model definitions across features or import another feature's private data implementation. A shared DTO or public feature interface must be reviewed before other members depend on it.

## 4. Daily sequence (all members)

1. Open your Trello card; read the acceptance criteria, dependencies and your feature guide. Confirm actual task/CI IDs with the register.
2. From a clean checkout branch from latest `develop` using the commands below; if your branch already exists, reuse it. Keep personal work committed or safely stashed before switching.
3. Implement models and fake responses first. Build UI against them without waiting for another service. Keep mocks visibly labeled and local; use existing fixtures.
4. Add unit/widget tests for success, empty/loading/error and relevant role conditions. Implement the real adapter against the agreed contract in the same feature or a follow-up PR. Coordinate before modifying shared files.
5. Run verification from the app directory, inspect staged diff, make meaningful Conventional Commits and open a PR to develop. Use the root contribution rules. One independent reviewer must approve; if shared infrastructure changed, coordinate with its owner.
6. Link PR, contract revision, tests and screenshots to the task. Mark mock-ready separately from real-integrated and done. Report blockers at daily coordination.

```bash
git status
git switch develop
git pull --ff-only
git switch -c feature/expert-review
# example branch: use your assigned feature
```

Before requesting review, synchronize with develop using the team's reviewed workflow (for example `git fetch origin` followed by `git merge origin/develop` while on your feature branch). Resolve conflicts with owners; never force-push shared branches. Commit only intended feature files and mirrored tests. Use `git diff --cached` to inspect. Follow CONTRIBUTING.md for review and CR references.

## 5. Integration handoffs

| Producer | Consumer | Agree before coding |
|---|---|---|
| Habib | All features | Session state, authenticated user ID/role, expiry and logout clearing |
| Henok | Daniel | Case detail assessment object; AI widget receives data rather than fetching provider |
| Daniel | Henok, Eyobed | Preliminary label/confidence/reason and display fallback |
| Henok | Eyobed | Protected case/photo details, case status and referral linkage |
| Eyobed | Dureti | WorkerReplied event backend-side; mobile case ID and notification click destination |
| Dureti | Henok | Inbox badge provider; route `/cases/:id` |
| Robel | Eyobed | Summary widget and matching report filters; report download flow |

## 6. Completion levels

- Design-ready: screen states, route and interface agreed.
- Mock-ready: feature functions locally against labeled fake data; relevant tests pass.
- Integrated: real backend contract verified, compatible SHA recorded and real tests pass.
- Done: independent review/merge, acceptance evidence and CI register/CR status updated. Mock-ready is not complete implementation.

No separate project baseline is established by a feature merge. The CCB controls BL1, BL2 and BL3 across both repositories.
