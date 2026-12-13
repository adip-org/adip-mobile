# Vendored Superpowers skills

Copied, unchanged, from https://github.com/obra/superpowers
at commit `522986dabe61efd8bee711a6ffe30df679cf6195` (2026-12-11). MIT License: see `LICENSE`.

They are here so that **every** coding assistant on the team gets the same
workflow, including assistants that cannot install plugins.

| Skill | Use it when |
|---|---|
| `brainstorming` | Before building anything new: agree what to build first |
| `writing-plans` | You have an agreed design; turn it into small tested steps |
| `test-driven-development` | Writing any feature or bug fix: test first, watch it fail |
| `systematic-debugging` | Any bug, failing test or surprise: find the root cause first |
| `verification-before-completion` | Before saying "done", "fixed" or "passing" |
| `requesting-code-review` | Before opening a pull request |
| `receiving-code-review` | When you get review comments |

## What is different from upstream

- Only the seven skills above are copied. Not copied: `using-superpowers`,
  `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`,
  `using-git-worktrees`, `finishing-a-development-branch`, `writing-skills`,
  `diagnosing-superpowers`, and every script.
- The brainstorming "visual companion" (a local browser server) is not copied.
  If the skill offers it, stay in text.
- Where a skill names a skill that is not here, do this instead:
  - `executing-plans` / `subagent-driven-development`: do the plan's tasks yourself, one at a time,
    ticking each checkbox, running its tests, and committing after each task.
  - `using-git-worktrees` / `finishing-a-development-branch`: use the
    `commit-and-pr` skill in `.agents/skills/commit-and-pr/`.
  - "Dispatch a subagent": if your tool cannot, do the step yourself.

## Order of authority

`AGENTS.md` > project skills in `.agents/skills/` > these Superpowers skills.

## Using the full plugin instead

If your tool supports plugins, you may install the full Superpowers plugin
(see the upstream README for your tool). `AGENTS.md` still wins over it.

## Updating

Do not edit these files. To update, copy the same seven skills from a newer
upstream commit, update the commit SHA above, and open a PR.
