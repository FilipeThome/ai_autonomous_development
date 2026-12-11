---
name: autonomous-delivery
description: Runs the full delivery pipeline for a feature, bugfix, or ticket across Kotlin, Java, React, Rust, Python, and Go - architect, implementers (parallel on disjoint slices), tests, security engineer, review analyst, then a final rigorous review and security review - with a delivery record that proves every gate passed in order. Use when the user asks to deliver, implement, fix, or finish a change.
disable-model-invocation: true
---

# Autonomous delivery

The orchestrator runs every gate below in order, without waiting for the user between gates. The next gate starts only after the current one passes. Only the implement gate fans out, and each implementer writes only its own slice.

## Delivery record

When the task starts, copy [RECORD_TEMPLATE.md](RECORD_TEMPLATE.md) to `.agents/runs/<task-id>.md`. Write the user's request verbatim and the acceptance criteria before the first gate. Each gate writes its verdict and evidence in its row before the next gate starts. The task is done only when `scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md` (or `.sh`) passes.

## Before the pipeline

Classify and size. A question gets an answer and stops; no record is needed. A small fix inside one existing boundary skips the design gate. Pick tier S, M, or L from `.agents/skills/parallel-delivery/SKILL.md`. Tier M and L need a slice plan that `check_slices` accepts before gate 2; implementers handle `split` and `blocked` as that skill says. Kotlin stays Kotlin unless the user asks for a port.

## Pipeline

| # | Gate | Who | Procedure | Pass |
| --- | --- | --- | --- | --- |
| 1 | architect | `architect` (threat model from `security-engineer` when security-relevant) | `.agents/skills/architecture-review/SKILL.md` | `approved`, or `skipped: <reason>` for a small fix inside one boundary |
| 2 | implement | `kotlin-engineer`, `java-engineer`, `react-engineer`, `rust-engineer`, `python-engineer`, `go-engineer`; `integrator` for slices | stack skill, `ub-mode`, `.agents/skills/parallel-delivery/SKILL.md` for tier M or L | `done` |
| 3 | test | `test-engineer` | the real test command of the target application, on the integrated branch; tests hold the `TST-*` principles in `.agents/skills/engineering-principles/PRINCIPLES.md` | `passed` |
| 4 | security | `security-engineer` | `.agents/skills/cybersecurity/SKILL.md`: vulnerability hunt on the diff, dependencies, and configuration | `secure`, or `skipped: <reason>` when no trust boundary changed |
| 5 | review-analysis | `reviewer` | `.agents/skills/review-analysis/SKILL.md`: request vs decision vs code vs tests, and code vs itself | `accepted` |
| 6 | rigorous-review | `reviewer` | `.agents/skills/rigorous-review/SKILL.md`: code-review stage, then security-review stage | `accept` |
| 7 | security-review | `security-engineer`, or the host's own `security-review` subagent | `.agents/skills/security-review/SKILL.md` on `branch changes` | `no issues`, or `no critical or high` |

Gates 6 and 7 always run, on the final diff, even when gate 4 was skipped.

## When a gate fails

1. Record the rejection in the `Loop log` with the reason.
2. Route each finding to the implementer that owns the file (`scripts/check_slices.ps1 -Owner <path>` with a slice plan). An architecture finding, or a deviation the decision cannot absorb, goes back to the architect.
3. After the fix, run again from gate 3 (test) through gate 7. A passed gate does not stay passed after the code changes.
4. Stop after three failed loops of the same gate. Mark the record `blocked`, report the open findings, and wait for the user.

## Incident

When a log or a failing command is present, follow `.agents/skills/diagnostics-self-heal/SKILL.md` before the implementer.

## Commands

Print the pipeline with `scripts/run_delivery.ps1 -Task "<task>"` or `scripts/run_delivery.sh -Task "<task>"`. Add `-LogFile` for a log, `-Plan` for a slice plan, and `-Record` to check a delivery record. The scripts do not launch a model.

## Learning

When a review or a failure finds a repeated mistake, add one rule to `memory/memory.md` and one pattern to `memory/error_patterns.md`. A rule is one sentence an agent can follow next time. Do not store a narrative.
