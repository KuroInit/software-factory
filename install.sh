#!/usr/bin/env bash
# Symlinks Claude agents/skills into ~/.claude and copies Codex profiles into ~/.codex. Safe to re-run.
set -euo pipefail
SF="$(cd "$(dirname "$0")" && pwd)"

link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "skip: $dst exists and is not a symlink" >&2; return
  fi
  ln -sfn "$src" "$dst" && echo "linked $dst"
}

for f in "$SF"/claude/agents/*.md; do link "$f" "$HOME/.claude/agents/$(basename "$f")"; done
for d in "$SF"/claude/skills/*/; do link "${d%/}" "$HOME/.claude/skills/$(basename "$d")"; done
# Copied, not linked: Codex writes machine-local state (hook trust hashes) into the profile it loads.
# Re-run after editing a profile; Codex re-asks to trust hooks once afterwards.
for f in "$SF"/codex/*.config.toml; do
  dst="${CODEX_HOME:-$HOME/.codex}/$(basename "$f")"
  mkdir -p "$(dirname "$dst")"; rm -f "$dst"; cp "$f" "$dst" && echo "copied $dst"
done

[ -d "$HOME/.agents/skills/rex-teams" ] || echo "note: rex-teams not installed: npx skills add -g campfireshuffle/rex-teams"
