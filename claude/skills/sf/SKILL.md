---
name: sf
description: Run the software factory on a request. This session becomes the orchestrator, which plans, dispatches Codex coder/tester and the git agent into Rex panes, and reviews.
argument-hint: "What to build or fix (or: address comments on PR #N)"
disable-model-invocation: true
---

For this request, read `~/Documents/software-factory/claude/agents/orchestrator.md` and act as that orchestrator. Follow every rule in it, starting from **On start**.

Request: $ARGUMENTS

If this session isn't running on Opus, tell the user once (suggest `/model opus`) and then continue.
