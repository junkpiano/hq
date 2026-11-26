#!/usr/bin/env bash
# Symlink this repo as the `mstack` skill into each coding agent's user-level
# skills directory, so `git pull` here updates every agent. Agents whose config
# dir is missing are skipped. Re-running is safe.
set -eu

src="$(cd "$(dirname "$0")" && pwd)"

# agent config dir -> its skills dir
TARGETS="
$HOME/.claude:$HOME/.claude/skills
$HOME/.codex:$HOME/.agents/skills
$HOME/.gemini:$HOME/.gemini/skills
$HOME/.cursor:$HOME/.cursor/skills
$HOME/.copilot:$HOME/.copilot/skills
$HOME/.config/opencode:$HOME/.config/opencode/skills
"

for t in $TARGETS; do
  agent="${t%%:*}" dir="${t#*:}"
  [ -d "$agent" ] || continue
  dest="$dir/mstack"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "skip   $dest (real directory; remove it to install)"
    continue
  fi
  mkdir -p "$dir"
  ln -sfn "$src" "$dest"
  echo "linked $dest"
done
