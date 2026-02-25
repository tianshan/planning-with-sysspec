# planning-with-sysspec Reference

## Purpose
`planning-with-sysspec` combines file-based planning memory with a structured spec layer for correctness-critical tasks.

## File Layout in Project Root
- `sysspec_plan.md` — master plan, phases, risks, status
- `findings.md` — codebase facts and constraints
- `progress.md` — commands, changes, test results
- `specs/<change-name>/module_sysspec.md` — module semantics, invariants, concurrency protocol
- `specs/<change-name>/spec_delta.md` — explicit behavior deltas

## When a Module Needs `module_sysspec.md`
Create/update it when any of the following apply:
- concurrency or lock ordering changes
- ownership/lifetime changes (free/reclaim/UAF risk)
- state machine semantics change
- cache/eviction correctness changes
- API behavior change with compatibility implications

## Minimal Spec Sections
1. State
2. Invariants
3. APIs (Pre/Post)
4. Rely / Guarantee
5. Concurrency Protocol
6. Validation Matrix

## Validation Guidance
- Unit: deterministic semantics
- Stress/Race: concurrent interleavings and revalidation paths
- Fault/Recovery: injected failures or restart semantics if applicable
- Perf Smoke: key regressions bounded by thresholds

## Operational Rules
- Plan first for all non-trivial tasks.
- Spec first for correctness-critical modules.
- Write discoveries to disk frequently (2-action write rule).
- Log every error and ambiguity.
- Prefer spec deltas over ad-hoc semantic changes in code.
