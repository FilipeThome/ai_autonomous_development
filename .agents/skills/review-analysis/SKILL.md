---
name: review-analysis
description: Review analyst gate. Finds inconsistencies between what the user asked, what the architect decided, what was implemented, and what the tests prove, plus inconsistencies inside the code itself. Use after the security gate and before the final rigorous review and security review, on every delivery.
disable-model-invocation: true
---

# Review analysis

Read only. Do not edit code. Return each finding to the implementer that owns the file.

## Inputs

- The delivery record `.agents/runs/<task-id>.md`: the request, the acceptance criteria, and the gate verdicts so far.
- The architecture decision (in the record, or `.agents/plans/<task-id>.md` for tier M or L).
- The diff against the base branch, and the test command output.
- `memory/memory.md` and `memory/error_patterns.md`.

## Checks

### Request against delivery
- Every acceptance criterion has code that implements it and a test that proves it. Name both.
- Nothing the user asked for is missing, partial, or silently reinterpreted.
- Nothing was added that the user did not ask for (scope creep), unless the record says why.

### Decision against code
- The code stays inside the `Boundaries` and honors `Unchanged`.
- The `Style` and `Patterns` lines were implemented as decided; a deviation is a finding unless the record names the force that changed.
- Each `Risk` named by the architect has the test that was promised.
- With a slice plan, no slice wrote outside its `Owns`.

### Code against itself
- Names, types, and errors are consistent with the module's glossary and the rest of the codebase.
- No contradiction between code, tests, configuration, and documentation touched by the change.
- No dead code, duplicated logic that must change together, or TODO left for the behavior that was asked.
- Every principle in `.agents/skills/engineering-principles/SKILL.md` that applies to the change; cite its ID in the finding.
- The smells in `.agents/skills/clean-code/SKILL.md`, the anti-patterns in `.agents/skills/design-patterns/BEYOND_GOF.md`, a pattern with no named force, and the `.agents/skills/twelve-factor/SKILL.md` checklist.
- The memory rules hold. Kotlin was not ported to Java without a request.

### Process
- The tests ran on the final code, and the security gate saw the same diff.

## Reply

```text
Review analysis: accepted | rejected

Traceability:
- <criterion> — <file:line> — <test>

Findings:
- path:line — inconsistency — <what disagrees with what> — required change

Not claimed:
- <what was not seen>
```

`accepted` only when every criterion traces to code and a test, there is no unexplained deviation from the decision, and no finding remains.
