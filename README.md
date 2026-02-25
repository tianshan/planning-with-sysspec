# Planning with SYSSPEC

**File-based planning meets specification-driven engineering — bring formal rigor to your AI coding workflow.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Claude Code Plugin](https://img.shields.io/badge/Claude_Code-Plugin-blueviolet)](https://claude.ai)
[![Based on planning-with-files](https://img.shields.io/badge/Based_on-planning--with--files-green)](https://github.com/OthmanAdi/planning-with-files)
[![Inspired by SysSpec](https://img.shields.io/badge/Inspired_by-SysSpec_FAST'26-orange)](https://llmnativeos.github.io/specfs/)

## What is This?

This is a [Claude Code](https://claude.ai) skill that extends the [planning-with-files](https://github.com/OthmanAdi/planning-with-files) pattern with a **SYSSPEC-style specification layer** for correctness-critical system engineering.

Where `planning-with-files` uses three persistent markdown files (plan, findings, progress) as working memory, this skill adds **structured module specifications** and **spec deltas** — so your AI agent doesn't just *plan* the work, it *specifies the semantics* before writing code.

## Motivation

### The Planning Foundation

The [planning-with-files](https://github.com/OthmanAdi/planning-with-files) project by [@OthmanAdi](https://github.com/OthmanAdi) pioneered the insight that AI agents work better when they treat the **filesystem as persistent memory**:

> Context Window = RAM (volatile, limited)
> Filesystem = Disk (persistent, reviewable)

Three markdown files — `task_plan.md`, `findings.md`, `progress.md` — keep the agent grounded across long sessions. This pattern, inspired by Manus AI, has proven remarkably effective for multi-step tasks.

**But for system-level engineering, planning alone isn't enough.**

### The Specification Gap

When your task involves concurrency, state management, or lifecycle ownership, prose-based plans can't capture the precision you need. A plan might say "add a cache with LRU eviction," but it won't specify:

- What invariants must hold across concurrent access?
- What are the pre/post-conditions for each API?
- What does the caller rely on, and what does the module guarantee?
- What lock ordering prevents deadlocks?

This is exactly where formal specifications shine — and where LLMs, guided by the right structure, can help developers think more rigorously.

### The SysSpec Insight

The paper [**"Sharpen the Spec, Cut the Code"**](https://arxiv.org/html/2512.13047) (Liu et al., Shanghai Jiao Tong University, [FAST'26](https://llmnativeos.github.io/specfs/)) demonstrated that LLMs can generate correct, production-grade file system code from structured specifications. Their SysSpec framework defines three specification layers:

| SysSpec Layer | What It Captures |
|---|---|
| **Functionality** | Pre/post-conditions, invariants, system algorithm, intent |
| **Modularity** | Rely/guarantee contracts, interface boundaries, context-bounded synthesis |
| **Concurrency** | Lock specifications, multi-granularity protocols, two-phase generation |

Key results: 100% functional correctness on capable models, thread-safety from 0% to 100% with concurrency specs, and 3–5x development speedup.

**This skill adapts the SysSpec philosophy for everyday AI-assisted development** — not to generate entire file systems, but to bring specification discipline to any correctness-critical task.

## What This Skill Extends

Building on planning-with-files, this skill adds:

| Extension | What It Adds |
|---|---|
| **Module Specs** (`module_sysspec.md`) | Structured state/invariants/APIs/concurrency protocol for critical modules |
| **Spec Deltas** (`spec_delta.md`) | Explicit behavior change patches — no silent semantic drift |
| **Spec-First Workflow** | Phases C (Specify) and F (Evolve) in the execution workflow |
| **Validation Matrix** | Per-module test strategy covering unit, stress, fault, and perf |
| **Rely/Guarantee** | Formal-ish contracts between modules and their callers |
| **Concurrency Protocol** | Explicit lock ordering, thread-safety rules, forbidden patterns |

## Quick Install

### Claude Code (Recommended)

```bash
# From the plugin marketplace
/plugin marketplace add tianshan/planning-with-sysspec
/plugin install planning-with-sysspec@planning-with-sysspec
```

### Manual Installation

```bash
# Clone and symlink
git clone https://github.com/tianshan/planning-with-sysspec.git
mkdir -p ~/.claude/plugins
ln -s $(pwd)/planning-with-sysspec ~/.claude/plugins/planning-with-sysspec
```

## Usage

Invoke the skill in Claude Code:

```
/planning-with-sysspec
```

Or reference it in your prompt:

```
Use planning-with-sysspec. Create sysspec_plan.md/findings.md/progress.md,
identify critical modules, draft module SYSSPECs, then implement in small
verified patches.
```

## The 5-File Pattern

| File | Purpose | When to Update |
|---|---|---|
| `sysspec_plan.md` | Phases, goals, scope, risks, current status | After each phase |
| `findings.md` | Research notes, codebase facts, constraints | After each discovery |
| `progress.md` | Session log, commands, test results | Continuously |
| `specs/<name>/module_sysspec.md` | State, invariants, APIs, concurrency protocol | Before implementation; on semantic changes |
| `specs/<name>/spec_delta.md` | Structured behavior change patch | Before code changes that alter semantics |

The first three files are always created. The last two are added when your task touches **concurrency, state consistency, or lifecycle ownership**.

## Execution Workflow

```
Phase A:  Explore & Capture          → Read code, write findings.md
Phase B:  Plan                       → Create sysspec_plan.md with phases and criteria
Phase C:  Specify (SYSSPEC)          → Write module_sysspec.md (≤500 LoC/module)
Phase D1: Sequential Logic           → Implement core logic, no concurrency
Phase D2: Concurrency Instrumentation→ Add locks/atomics per §5 spec
Phase E1: SpecEval                   → Review code against module_sysspec.md
Phase E2: Test Execution             → Unit tests, stress tests, build checks
Phase F:  Evolve via Spec Delta      → Update spec_delta.md before changing semantics
```

## Module Spec Schema

For critical modules, `module_sysspec.md` includes six required sections — adapted from the SysSpec paper's three-layer framework:

```markdown
## 1. State           — Data structures, ownership, dependencies
## 2. Invariants      — Properties that must always hold (I1, I2, ...)
## 3. APIs (Pre/Post) — Contract + System Algorithm (recommended) + Intent (optional)
## 4. Rely/Guarantee  — Caller assumptions vs. module promises
## 5. Concurrency     — Per-lock specs (Protects/Pre/Post/Ordering rank), atomics, rules
## 6. Validation      — Test matrix: unit, stress/race, fault, perf
```

## Key Rules

1. **Plan First** — Never start without `sysspec_plan.md`
2. **Spec Before Code** — For concurrency/state tasks, write `module_sysspec.md` first
3. **2-Action Write Rule** — After every 2 read/search actions, persist findings to disk
4. **Read Before Decide** — Check plan and specs before architectural decisions
5. **Update After Act** — Log phases, tests, files changed, open risks
6. **Log Errors** — Every error and ambiguity gets recorded; unclear behavior triggers `spec_delta.md`
7. **Never Repeat Failures** — Track attempts; change approach on retry

## When to Use

**Use for:**
- Multi-step implementation tasks (3+ steps)
- Concurrency-sensitive or stateful system code
- Refactors with non-local impact
- Spec-first code generation with AI agents
- Bugfixes where root cause may be a missing constraint

**Skip for:**
- Quick Q&A or simple lookups
- Trivial single-file edits
- Formatting changes

## File Structure

```
planning-with-sysspec/
├── .claude-plugin/
│   └── plugin.json                          # Plugin manifest
├── README.md
├── IMPROVEMENTS.md                          # Roadmap and improvement plan
└── skills/
    └── planning-with-sysspec/
        ├── SKILL.md                         # Core skill definition & hooks
        ├── reference.md                     # Detailed usage reference
        ├── examples.md                      # Worked examples
        ├── scripts/
        │   ├── init-session.sh              # Initialize working files
        │   └── check-complete.sh            # Completion check (stop hook)
        └── templates/
            ├── sysspec_plan.md              # Plan template
            ├── findings.md                  # Findings template
            ├── progress.md                  # Progress log template
            ├── module_sysspec.md            # Module specification template
            └── spec_delta.md                # Spec delta template
```

## Acknowledgments

- **[planning-with-files](https://github.com/OthmanAdi/planning-with-files)** by [@OthmanAdi](https://github.com/OthmanAdi) — The foundation this skill builds upon. The persistent markdown planning pattern and the "filesystem as memory" philosophy originate from this project. Thank you for the excellent work and inspiration.

- **[SysSpec / SpecFS](https://llmnativeos.github.io/specfs/)** — The paper ["Sharpen the Spec, Cut the Code: A Case for Generative File System with SysSpec"](https://arxiv.org/html/2512.13047) by Qingyuan Liu et al. (Shanghai Jiao Tong University, FAST'26) demonstrated that structured specifications dramatically improve LLM-generated code correctness. The three-layer specification framework (functionality, modularity, concurrency) directly inspired the module spec schema used in this skill.

- **[Anthropic](https://www.anthropic.com/)** — For Claude and the Claude Code extensibility platform.

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes
4. Open a Pull Request

## License

MIT
