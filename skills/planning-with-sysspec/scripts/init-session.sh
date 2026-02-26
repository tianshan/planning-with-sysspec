#!/usr/bin/env sh
set -eu

CHANGE_NAME="${1:?Usage: init-session.sh <change-name> [root]}"
ROOT="${2:-.}"
PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$HOME/.claude/skills/planning-with-sysspec}"
SKILL_ROOT="$PLUGIN_ROOT/skills/planning-with-sysspec"

SPEC_DIR="$ROOT/specs/$CHANGE_NAME"
mkdir -p "$SPEC_DIR"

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

copy_if_missing "$SKILL_ROOT/templates/sysspec_plan.md" "$SPEC_DIR/sysspec_plan.md"
copy_if_missing "$SKILL_ROOT/templates/findings.md" "$SPEC_DIR/findings.md"
copy_if_missing "$SKILL_ROOT/templates/progress.md" "$SPEC_DIR/progress.md"

echo "Initialized planning-with-sysspec files in $SPEC_DIR"
echo "Tip: also create module_sysspec.md and spec_delta.md in $SPEC_DIR for correctness-critical changes."
