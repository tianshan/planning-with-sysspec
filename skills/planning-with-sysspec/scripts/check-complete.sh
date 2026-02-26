#!/usr/bin/env sh
set -eu

# Search for sysspec_plan.md under specs/*/
found=0
for plan in specs/*/sysspec_plan.md; do
  [ -f "$plan" ] || continue
  found=1
  if grep -qi "Status: .*complete" "$plan"; then
    echo "[planning-with-sysspec] Task status appears COMPLETE in $plan"
  else
    echo "[planning-with-sysspec] Task not marked complete in $plan. Review remaining phases/checklists."
  fi
done

if [ "$found" -eq 0 ]; then
  exit 0
fi
