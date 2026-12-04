# Software Factory

Claude plans and reviews, Codex writes and tests, Claude does git, and you approve every commit, push and PR. Each worker runs in its own Rex pane through [rex-teams](https://github.com/campfireshuffle/rex-teams), so you can watch them.

## Setup

```bash
npx skills add -g -y campfireshuffle/rex-teams   # once
~/Documents/software-factory/install.sh       # links agents/skills, copies Codex profiles (re-run after editing them)
```

Add to `~/.zshrc`:

```bash
alias sf='claude --agent orchestrator --model opus --effort high --settings ~/Documents/software-factory/claude/settings.json'
```

Then run `sf` in a Rex pane inside any repo and describe the work.

Or, from any Claude session already open in a Rex pane, type `/sf <request>`. That session becomes the orchestrator. It uses whatever model the session is on, so switch with `/model opus` if needed. The git gate still holds, because the git agent always starts with `claude/settings.json`.

## Agents, models, skills

| Agent | Runs on | Model / effort | Defined in | Skills |
|---|---|---|---|---|
| orchestrator (plan + review) | Claude | Opus, high | `claude/agents/orchestrator.md` | grilling, domain-modeling, codebase-design, research, prototype, writing-for-agents, ponytail, ponytail-review, code-review, security-review, rex-teams |
| coder | Codex | gpt-6.2-sol, medium | `codex/sf-coder.config.toml` | ponytail (ultra), tdd, diagnosing-bugs |
| tester | Codex | gpt-6.2-sol, medium | `codex/sf-tester.config.toml` | tdd, ponytail (ultra), diagnosing-bugs |
| git | Claude | Haiku, low | `claude/agents/git.md` | mattpocock-skills:pr |

To change a model, edit the `model` line in that agent's file and the matching row in the orchestrator's launch table.

## Flow

1. The orchestrator plans subtasks. You approve the plan, and you get a macOS notification whenever it's waiting on you.
2. It creates one worktree per request (`../<repo>-wt/<slug>` on branch `sf/<slug>`, from a freshly fetched origin).
3. Each subtask runs in order: fresh coder pane → fresh tester pane → light review → git commit. Up to 3 fix rounds go back to the same coder pane, then it asks you.
4. A full review runs on the whole branch. Then git pushes once and opens a **draft** PR. You mark it ready and you merge.
5. "Address comments on PR #N" reruns the same cycle on that PR's worktree. Worktrees for merged or closed PRs are removed the next time `sf` starts.

Nothing (plans, notes) is written into the repo. No commit or PR carries Claude attribution.

## Human gate

`claude/settings.json` applies to every session started with `--settings` pointing at it (`sf` and the git agent):
- **Prompts you:** `git push`, `merge`, `rebase`, `reset`, `gh pr create` and `gh pr ready`.
- **Denied:** `gh pr merge` and force-push.
- **No prompt:** `git commit`. The "only on `sf/*` branches" rule is enforced by `git.md`, not by permissions.

Don't start those sessions with `bypassPermissions`, because that skips the prompts. Codex workers run in `workspace-write` and are told never to touch git.

## Not included

- A docs agent.
- Spawning on remote hosts (rex-teams limitation).
