---
name: commit-and-pr
description: Use when committing, pushing or opening a pull request in adip-mobile. Applies the team's branch, Conventional Commit and PR rules from docs/CONTRIBUTING.md.
---

# Commit and open a pull request

Full rules: `docs/CONTRIBUTING.md`. This is the short version. **Ask the person before you push or open a PR.**

## 1. Branch

- Work on `feature/<feature>` made from the latest `develop`. Never commit on `main` or `develop`.
- Approved change request: `bugfix/CR-xxx`. Emergency from main: `hotfix/<name>`.

```bash
git switch develop
git pull --ff-only
git switch -c feature/<feature>        # or: git switch feature/<feature> if it exists
```

## 2. Check before committing (all must pass, paste the real output)

```bash
dart format lib test
flutter analyze
flutter test
```

## 3. Stage only your files

```bash
git status
git add lib/features/<feature> test/features/<feature>     # only what you changed
git diff --cached                                          # read it
```

Never stage: `config/dev.json`, `.env`, keystores (`*.jks`, `key.properties`), `build/`,
screenshots with real personal data, or files owned by someone else that you did not agree to change.

## 4. Commit message

```text
type(scope): imperative summary under 72 chars

Task: <real Trello task ID>
CI: <real CI ID(s) from the register>
Reason: <why, if not obvious>
Tests: flutter test → All tests passed (N tests)
```

- **type**: feat, fix, docs, refactor, test, chore, build, ci, perf, style
- **scope**: auth, crop, ai, review, notifications, reports, network, ui, mobile, deps, android, ci
- Add ` [CR-xxx]` to the subject only for a **real** approved change request.
- One logical change per commit. `pubspec.yaml` and `pubspec.lock` go in the same commit.
- Never invent task IDs, CI IDs, CR numbers or test results. If you do not know one, leave the line out and tell the person.

Examples: `feat(crop): add new report form`, `fix(network): stop retrying 401 responses`.

## 5. Push and open the PR (after the person says yes)

```bash
git push -u origin feature/<feature>
gh pr create --base develop --title "<same as commit subject>" --body-file <filled template>
```

Fill **every** section of `.github/pull_request_template.md`: summary, task, CI IDs,
contract revision + backend SHA, mock or real mode, test output, screenshots (synthetic data,
labelled mock/real), limitations. Request a reviewer who is not the author.
Before asking for review, follow `.agents/skills/superpowers/requesting-code-review/SKILL.md`.

## 6. After review

Follow `.agents/skills/superpowers/receiving-code-review/SKILL.md`. Re-run the checks after
changes. Never force-push a shared branch. Never merge your own PR without an independent approval.
