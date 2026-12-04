# Software Factory

Claude plans and reviews, a coding CLI of your choice (Codex by default) writes and tests, Claude does git, and you approve every push and PR. Each worker runs in its own Rex pane through [rex-teams](https://github.com/campfireshuffle/rex-teams), so you can watch them.

## Setup

Needs Rex, Claude Code, and whichever worker CLI you pick.

```bash
npx skills add -g -y campfireshuffle/rex-teams   # once
git clone https://github.com/KuroInit/software-factory && software-factory/install.sh
```

`install.sh` asks which CLI and model each role uses, then links everything into place. Re-run it any time to change your answers; your previous answers are the defaults. `install.sh --defaults` skips the questions.

Then run `sf` in a Rex pane inside any repo and describe the work. Or, from a Claude session already open in a Rex pane, type `/sf <request>`. That session becomes the orchestrator on whatever model it's using.

## Roles and what you can change

| Role | Runs on | Default | Configurable | Instructions |
|---|---|---|---|---|
| orchestrator (plan + review) | Claude Code | Opus, high effort | model, effort | `claude/agents/orchestrator.md` |
| coder | Codex, Claude Code, or any CLI | Codex gpt-6.2-sol, medium | CLI, model, effort | `roles/coder.md` |
| tester | Codex, Claude Code, or any CLI | Codex gpt-6.2-sol, medium | CLI, model, effort | `roles/tester.md` |
| git | Claude Code | Haiku | model | `claude/agents/git.md` |

The orchestrator and git agent stay on Claude Code because the plan/review loop runs on Claude Code subagent definitions, and the push/PR approval gate is a Claude Code permission file.

Coder and tester instructions are plain Markdown in `roles/`. The orchestrator pastes the role file at the top of every task, so they work with any CLI. For a **custom** CLI, give the command that starts it interactively; rex-teams appends the task prompt as the last argument, and the worker must report back the way the task's rex-teams instructions say.

Your answers are saved in `~/.config/software-factory/config.sh`. The launch commands the orchestrator uses are generated into `~/.config/software-factory/workers.md`.

Skills the defaults use: ponytail and mattpocock-skills (grilling, tdd, code-review, pr, …). Without them the agents still run; they skip those steps.

## Flow

1. The orchestrator plans subtasks. You approve the plan, and you get a macOS notification whenever it's waiting on you.
2. It creates one worktree per request (`../<repo>-wt/<slug>` on branch `sf/<slug>`, from a freshly fetched origin).
3. Each subtask runs in order: fresh coder pane → fresh tester pane → light review → git commit. Up to 3 fix rounds go back to the same coder pane, then it asks you.
4. A full review runs on the whole branch. Then git pushes once and opens a **draft** PR. You mark it ready and you merge.
5. "Address comments on PR #N" reruns the same cycle on that PR's worktree. Worktrees for merged or closed PRs are removed the next time `sf` starts.

Nothing (plans, notes) is written into the repo. No commit or PR carries Claude attribution.

## Human gate

`claude/settings.json` applies to `sf` and the git agent:
- **Prompts you:** `git push`, `merge`, `rebase`, `reset`, `gh pr create` and `gh pr ready`.
- **Denied:** `gh pr merge` and force-push.
- **No prompt:** `git commit`. The "only on `sf/*` branches" rule is enforced by `git.md`, not by permissions.

Don't start those sessions with `bypassPermissions`, because that skips the prompts. Codex workers run in `workspace-write` with network access (needed to report to Rex). All workers are told never to touch git, but only Codex's sandbox limits where they can write.

## Not included

- A docs agent.
- Spawning on remote hosts (rex-teams limitation).
