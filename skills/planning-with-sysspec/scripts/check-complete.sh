#!/usr/bin/env sh
set -eu

PLAN_FILE="sysspec_plan.md"

if [ ! -f "$PLAN_FILE" ]; then
  exit 0
fi

if grep -qi "Status: .*complete" "$PLAN_FILE"; then
  echo "[planning-with-sysspec] Task status appears COMPLETE in $PLAN_FILE"
else
  echo "[planning-with-sysspec] Task not marked complete. Review remaining phases/checklists."
fi
