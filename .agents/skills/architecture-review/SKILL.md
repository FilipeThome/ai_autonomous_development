---
name: architecture-review
description: Reviews a design and returns approval or required changes before cross-module implementation. Use when adding a feature, a dependency, a module, or a new boundary in Kotlin, Java, or React.
disable-model-invocation: true
---

# Architecture review

Read memory and the stack playbook. Do not edit application code in this gate.

## You decide the architecture

Analyze the requirements first, then choose. Read with this skill:

- `.agents/skills/architecture-patterns/SKILL.md`: how to decide, and the `Requirements`, `Forces`, `Style`, `Patterns`, `Rejected`, `Fitness`, `Twelve-factor`, and `Security` lines. The catalog of every style is `STYLES.md`; integration, data, resilience, security, and migration patterns are in `CATALOG.md`.
- `.agents/skills/clean-code/SKILL.md`: the dependency rule and the component principles for module boundaries.
- `.agents/skills/engineering-principles/SKILL.md`: the Architecture, Security, and module-level Design principles. Name the principles that drove the decision in `Forces` and the ones traded away in `Rejected`, by ID.
- `.agents/skills/twelve-factor/SKILL.md`: for every deployable service or frontend.
- `.agents/skills/ub-mode/SKILL.md`: the design must let implementers work test-first in small verified units; reject a plan that cannot.
- For security-relevant work (authentication, authorization, personal data, external input, a new dependency or integration, an LLM or agent), ask the `security-engineer` for a threat model before approving. The procedure is `.agents/skills/cybersecurity/SKILL.md`.

## Approve only when all are true

- The change fits the current module boundaries, or the new boundary is explicit.
- Kotlin modules stay Kotlin unless the user asked to port them.
- Domain code stays free of framework types when the app is already split that way.
- The new dependency has a caller and no duplicate of an existing library.
- The test boundary is named (unit, slice, or UI).
- The style and patterns answer named forces from the requirements, and the rejected options are recorded.
- A huge or high-throughput system has a `CQRS` line per evaluated module, backed by numbers, as `.agents/skills/architecture-patterns/CQRS.md` requires.
- Security-relevant work has a threat model with no open critical or high threat.

## Reply in this shape

```text
Decision: approved | changes required
Stack: kotlin | java | react | rust | python | go | mixed
Boundaries: which modules may change
Data flow: who calls whom
Unchanged: what this change must not rewrite
Risk: one concrete risk and how the test will catch it
Tier: S | M | L
Slices: none for tier S; otherwise the plan from .agents/skills/parallel-delivery/PLAN_TEMPLATE.md
```

Add the lines from `architecture-patterns` (`Requirements` through `Security`) below that block.

For tier M or L, approve only when every file the change touches has exactly one owning slice and `check_slices` accepts the plan.

If the boundary is unclear, the decision is `changes required`. Do not invent a module layout the repository does not already use.
