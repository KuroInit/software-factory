#!/usr/bin/env bash
# Symlinks the factory into ~/.claude and ~/.codex. Safe to re-run; never overwrites a real file.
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
for f in "$SF"/codex/*.config.toml; do link "$f" "${CODEX_HOME:-$HOME/.codex}/$(basename "$f")"; done

[ -d "$HOME/.agents/skills/rex-teams" ] || echo "note: rex-teams not installed: npx skills add -g campfireshuffle/rex-teams"
