---
name: planning-with-sysspec
version: "1.0.0"
description: File-based planning + SYSSPEC-style structured specs for complex system and concurrency tasks. Creates persistent planning files and module specs/spec deltas for spec-first implementation and evolution.
user-invocable: true
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - WebFetch
  - WebSearch
hooks:
  PreToolUse:
    - matcher: "Write|Edit|Bash|Read|Glob|Grep"
      hooks:
        - type: command
          command: "for f in specs/*/sysspec_plan.md; do [ -f \"$f\" ] && head -40 \"$f\" && echo '---'; done 2>/dev/null || true"
  PostToolUse:
    - matcher: "Write|Edit"
      hooks:
        - type: command
          command: "echo '[planning-with-sysspec] File updated. If plan/spec semantics changed, update specs/<change-name>/sysspec_plan.md and progress.md.'"
  Stop:
    - hooks:
        - type: command
          command: "sh ${CLAUDE_PLUGIN_ROOT:-$HOME/.claude/skills/planning-with-sysspec}/skills/planning-with-sysspec/scripts/check-complete.sh 2>/dev/null || true"
---

# Planning with SYSSPEC

Use persistent markdown files as working memory **and** use structured module specs for correctness-critical work.

This skill extends file-based planning patterns (plan/findings/progress on disk) with a **SYSSPEC-like specification layer** for stateful and concurrency-sensitive engineering.

## What this skill changes vs file-only planning

This skill keeps the persistent planning pattern, but adds a **spec-first path** for system engineering. All files live under `specs/<change-name>/`:
- plan the task (`sysspec_plan.md`)
- capture discoveries (`findings.md`)
- log actions/results (`progress.md`)
- define key module semantics (`module_sysspec.md`)
- evolve behavior with explicit deltas (`spec_delta.md`)

## FIRST: Initialize Working Files

Before starting a complex task, create these files under `specs/<change-name>/`:

1. `specs/<change-name>/sysspec_plan.md`
2. `specs/<change-name>/findings.md`
3. `specs/<change-name>/progress.md`

For correctness-sensitive or concurrency-sensitive work, also create:
4. `specs/<change-name>/module_sysspec.md`
5. `specs/<change-name>/spec_delta.md` (if modifying existing behavior)

You can use `scripts/init-session.sh <change-name>` to create the base files automatically.

## Core Principle

Context Window = RAM (volatile, limited)  
Filesystem = Disk (persistent, reviewable)

- **Anything important gets written to disk.**
- **Anything correctness-critical gets written as structured spec, not only prose.**

## When to Use This Skill

Use for:
- Multi-step implementation tasks (3+ steps)
- System modules / storage / concurrency-sensitive code
- Refactors with non-local impact
- Spec-first code generation with AI agents
- Bugfixes where root cause may be a missing constraint/spec

Skip for:
- Quick Q&A
- Trivial single-file edits
- Simple formatting changes

## Required Files and Purposes

All files reside in `specs/<change-name>/`:

| File | Purpose | Update cadence |
|------|---------|----------------|
| `sysspec_plan.md` | Phases, goals, scope, risks, current status | After each phase |
| `findings.md` | Research notes, codebase facts, constraints | After each discovery |
| `progress.md` | Session log, commands/tests/results | Continuous |
| `module_sysspec.md` | State/invariants/APIs/concurrency protocol for key module | Before implementation + on semantic changes |
| `spec_delta.md` | Structured behavior change patch | Before code changes for behavior evolution |

## Critical Rules

### 1) Plan First
Never start a complex task without `specs/<change-name>/sysspec_plan.md`.

### 2) Spec Before Code (for critical paths)
If task touches concurrency/state consistency/lifecycle ownership:
- define or update `module_sysspec.md` first
- then implement code

### 3) The 2-Action Write Rule
After every 2 read/search/view actions, write key findings to `specs/<change-name>/findings.md` or `progress.md`.

### 4) Read Before Decide
Before architectural or behavioral decisions:
- read `specs/<change-name>/sysspec_plan.md`
- read relevant `specs/<change-name>/module_sysspec.md`

### 5) Update After Act
After completing a phase:
- mark phase status
- log tests run and results
- record files changed
- note open risks

### 6) Log Errors and Ambiguities
Every error and every spec ambiguity must be recorded.
If behavior is unclear, create/update `spec_delta.md` instead of silently guessing in code.

### 7) Never Repeat Failed Action
Track attempts; do not retry the same failing action unchanged.

## Execution Workflow (Agent)

### Phase A: Explore & Capture
1. Read existing code and docs
2. Write findings to `specs/<change-name>/findings.md`
3. Identify affected modules and concurrency/state risks

### Phase B: Plan
1. Create/update `specs/<change-name>/sysspec_plan.md`
2. Define phases, acceptance criteria, validation steps
3. Decide which modules require structured specs

### Phase C: Specify (SYSSPEC-like)
For each critical module, write/update `specs/<change-name>/module_sysspec.md` with:
- State
- Invariants
- API Pre/Post (+ System Algorithm, Intent)
- Rely/Guarantee
- Concurrency Protocol (per-lock specs)
- Validation Matrix

Target ≤500 LoC per module; if a module is larger, decompose into sub-modules with separate specs.

### Phase D1: Sequential Logic
1. Implement core logic assuming single-threaded execution — no locks, no atomics
2. Follow System Algorithm pseudocode from §3 of the module spec
3. Verify invariants hold in the single-threaded path

### Phase D2: Concurrency Instrumentation
1. Mechanically add locks/atomics per §5 Concurrency Protocol — no new logic
2. Insert lock acquisitions at boundaries identified in per-lock specs (Protects/Pre/Post)
3. Respect ordering ranks to prevent deadlocks
4. Re-check spec after each patch

### Phase E1: SpecEval
Review each implemented function against `specs/<change-name>/module_sysspec.md`:
- Pre/Post conditions satisfied?
- Invariants preserved?
- Concurrency protocol followed (lock ordering, protects, pre/post)?
- System Algorithm matches implementation?

### Phase E2: Test Execution
Run (as applicable):
- unit tests
- targeted stress/race tests
- build/lint/static checks
- perf smoke tests

### Phase F: Evolve via Spec Delta
If behavior changes or ambiguity is discovered:
1. Update `specs/<change-name>/spec_delta.md`
2. Update `specs/<change-name>/module_sysspec.md`
3. Then update code/tests

## Minimal SYSSPEC-like Schema (Required Sections)

For critical modules, `specs/<change-name>/module_sysspec.md` must include:

- `## 1. State`
- `## 2. Invariants`
- `## 3. APIs (Pre/Post)` — each API should include **System Algorithm** *(recommended)* and **Intent** *(optional)*
- `## 4. Rely / Guarantee`
- `## 5. Concurrency Protocol` — use **per-lock entries** (Protects / Pre / Post / Ordering rank) instead of flat lists
- `## 6. Validation Matrix`

## Error Protocol (3-Strike)

ATTEMPT 1: Diagnose & targeted fix  
ATTEMPT 2: Alternative method/tool/approach  
ATTEMPT 3: Revisit assumptions and spec

After 3 failures:
- summarize attempts
- cite exact errors
- propose a spec change or request guidance

## Anti-Patterns

| Don't | Do Instead |
|------|------------|
| Start coding from vague prompt | Create `specs/<change-name>/sysspec_plan.md` first |
| Encode behavior only in code | Write `specs/<change-name>/module_sysspec.md` |
| Silently change semantics while fixing bug | Create `specs/<change-name>/spec_delta.md` |
| Retry same failed command | Change approach and log it |
| Keep discoveries in chat-only context | Write `findings.md`/`progress.md` under `specs/<change-name>/` |
| Mix concurrency logic into core algorithm | Implement sequential logic first (D1), then layer concurrency (D2) |
| Ship code without spec review | Run SpecEval (E1) against `specs/<change-name>/module_sysspec.md` before testing |

## Quick Start

1. Initialize files: `sh <skill>/scripts/init-session.sh <change-name>`
2. Fill `specs/<change-name>/sysspec_plan.md` with scope/phases/validation plan.
3. For critical modules, create `specs/<change-name>/module_sysspec.md` from template.
4. Implement in small patches and continuously update `specs/<change-name>/progress.md`.
5. If semantics change, write `specs/<change-name>/spec_delta.md` before code edits.

## Suggested Invocation Prompt

"Use planning-with-sysspec. Create specs/<change-name>/ with sysspec_plan.md/findings.md/progress.md, identify critical modules, draft module SYSSPECs, then implement in small verified patches."
