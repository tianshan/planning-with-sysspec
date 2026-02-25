# Examples for planning-with-sysspec

## Example 1: dentry cache LRU + TTL (concurrency-sensitive)

### Prompt to agent
Use planning-with-sysspec for a dentry cache change:
- add LRU + TTL eviction
- maintain lock ordering
- add unit + race tests
Start by creating sysspec_plan.md/findings.md/progress.md and a module SYSSPEC.

### Expected outputs
- `sysspec_plan.md`
- `findings.md`
- `progress.md`
- `specs/add-dentrycache-lru-ttl/module_sysspec.md`
- `specs/add-dentrycache-lru-ttl/spec_delta.md`

### Example `spec_delta.md` summary
- prioritize expired entries during eviction
- preserve no-expired-hit guarantee
- add race test for lookup vs eviction promotion

---

## Example 2: rename path lock-order bugfix

### Why this needs SYSSPEC
`rename` often involves parent-child lock ordering, dentry/inode visibility, and failure rollback semantics.

### Required spec sections to emphasize
- Invariants: visibility and parent-child consistency
- Concurrency Protocol: lock ordering and revalidation
- Rely/Guarantee: caller lock assumptions and error semantics
- Validation Matrix: race and rollback tests

---

## Example 3: non-critical refactor
If work is a simple single-threaded refactor, use only:
- `sysspec_plan.md`
- `findings.md`
- `progress.md`
Skip `module_sysspec.md` unless semantics are changing.
