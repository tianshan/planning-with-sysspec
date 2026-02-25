#!/usr/bin/env sh
set -eu

ROOT="${1:-.}"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$HOME/.claude/skills/planning-with-sysspec}"
SKILL_ROOT="$PLUGIN_ROOT/skills/planning-with-sysspec"

mkdir -p "$ROOT/specs"

copy_if_missing() {
  src="$1"
  dst="$2"
  if [ ! -f "$dst" ]; then
    cp "$src" "$dst"
    echo "Created: $dst"
  else
    echo "Exists: $dst"
  fi
}

copy_if_missing "$SKILL_ROOT/templates/sysspec_plan.md" "$ROOT/sysspec_plan.md"
copy_if_missing "$SKILL_ROOT/templates/findings.md" "$ROOT/findings.md"
copy_if_missing "$SKILL_ROOT/templates/progress.md" "$ROOT/progress.md"

echo "Initialized planning-with-sysspec files in $ROOT"
echo "Tip: create specs/<change-name>/module_sysspec.md and spec_delta.md for correctness-critical changes."
