---
name: ub-mode
description: Disciplined way to write or change code - First Make it Work, Then Make it Right, then Practice. On by default for every code change in Kotlin, Java, React, Rust, Python, Go, or any language - implementation, refactoring, bug fixes, and tests. Use unless the user says "skip ub-mode" for that message.
disable-model-invocation: true
---


# ub-mode

Every time you are asked to make a change follow:
* First Make it Work.
* Then Make it Right.
* Follow Practice

# First Make it Work

## Laziness Protocol

* One decision lives in one place.
* Ship the smallest edit that solves the problem.

## Foundational Thinking

* Get the data shape right before you write the logic.
* Do first whatever helps every later phase.
* If a concurrent writer would matter, do not share state.

## TDD

* Write the failing test before you change the code.
* See it fail for the reason you expect.
* Make the smallest change that makes it pass.
* If an honest test is impractical, do not write a bad one.

## Redesign From First Principles

* Do not bolt a new requirement onto the old design.
* Ask what you would have built if it had been there from the start, think that through, and deliver it in pieces.

## Attack the Premise

* When two fixes that share one premise fail the same gate, write that premise in one sentence and count which actors hold the imbalance.
* Remove the assignment.
* Do not start another fix until you have done that.

## Subtract Before You Add

* Take complexity out before you add anything.

## Outcome-Oriented Execution

* Aim at the end state you can check.
* A break in the middle is allowed when you planned it and can undo it.

## Build the Lever

* If the work is not obvious at a glance, build the tool that does it.
* Do one unit by hand, then make the tool match that unit.

## Architecture

### Model the Domain

* Put the domain in a structure that makes the illegal states impossible.
* Maintain a glossary of domain terms.
* If the code is already clear and local, leave it.

### Boundary Discipline

* Check the data where it enters.
* Inside, trust it.
* Keep the business logic in a pure function.

### Type System Discipline

* Make the illegal value impossible to write.
* Parse outside data once, where it comes in.
* Do not silence the compiler.

### Make Operations Idempotent

* Running it twice, or running it after a crash halfway through, ends in the same state.

### Separate Before Serializing Shared State

* If they do not need the same mutable thing, give each its own.
* If they do, allow one writer, and enforce that in the structure.

# Then Make it Right

## Fix Root Causes

* Reproduce it.
* Fix the cause.
* A guard that only hides the crash is not a fix.

## Sequence work into verifiable units

* Finish one small unit and check it.
* Then start the next.

## Test Behavior, Not Implementation

* The test calls the code the way its user does and checks the result that user would see.
* If the test would still pass when every function returned nothing, throw it out.

## Crapper

* Use the crapper tool
* Reduce each function under  CRAP 10 by splitting it, by testing it, or both.
* Consider whether case statements are worth reducing.

## Dryer

* Use the dryer tool to eliminate duplication that rank 0.8 or above.

## Mutator

* Use the mutator tool
* Cover the uncovered.
* Kill the survivors.
* Delete dead code.

## Refactoring

* Pin what the code does.
* Change the structure.
* Prove the behavior did not change.

# Practice

## Keep a Log

* Keep a log of every action you take and the reason you took it.
* Report that log upon completion.

## Guard the Context Window

* Keep the main thread small.
* Send the bulk elsewhere, and keep the summary.

## Worktree Cleanup

* Find what is safe to remove, confirm nothing still in use needs it, then reclaim the disk.
* Uncommitted work waits for a decision.

## Commit and Push

* Commit often, in small ordered commits.
* Each commit says why, what changed, and how you proved it.
* Push to the main line at the end.

# In this repository

ub-mode governs how an implementer changes code. `AGENTS.md` still governs the gates and their order. When they disagree, the user wins, then `AGENTS.md`, then this skill.

## Precedence

* The user can turn ub-mode off for one message with "skip ub-mode", "no ub-mode", or "normal mode".
* Practice never commits or pushes on its own. Commit only when the user asks. Push only when the user asks, and never straight to `main` or `master` without that ask.
* In a tier M or L plan, each implementer applies ub-mode inside the files its slice owns. A need outside the slice is a `split` or `blocked` reply, not an edit.
* The log from Keep a Log goes in the final reply of the gate.

## Quality tools per stack

The crapper, dryer, and mutator tools are the reference. Use the equivalent the target repository already runs. Do not add a tool during an unrelated change; name the missing gate in the final reply instead.

| Gate | Kotlin and Java | React and TypeScript |
| --- | --- | --- |
| CRAP under 10 | JaCoCo or Kover coverage with the complexity report, or detekt `CyclomaticComplexMethod` | Jest or Vitest coverage with ESLint `complexity` |
| Duplication under 0.8 | PMD CPD | jscpd |
| Mutation | PIT (pitest) | Stryker |

| Gate | Rust | Python | Go |
| --- | --- | --- | --- |
| CRAP under 10 | `cargo llvm-cov` or tarpaulin coverage with Clippy `cognitive_complexity` | coverage.py with Ruff `C901` or radon | `go test -cover` with gocyclo or the golangci-lint complexity linters |
| Duplication under 0.8 | jscpd | jscpd or Pylint `duplicate-code` | dupl |
| Mutation | cargo-mutants | mutmut or Cosmic Ray | Gremlins or go-mutesting |

## TDD per stack

* Kotlin: JUnit 5, MockK, `runTest`. Run `./gradlew test` or `gradlew.bat test` after each meaningful increment.
* Java: JUnit 5, AssertJ when present. Run `mvn -q test` or the Gradle test task.
* React: React Testing Library through the user's view of the component. Run the lockfile's test command.
* Rust: unit tests beside the code, integration tests in `tests/`. Run `cargo test` after each meaningful increment.
* Python: pytest with fixtures and `parametrize`. Run `pytest`.
* Go: table-driven tests with `t.Run`. Run `go test -race ./...`.
