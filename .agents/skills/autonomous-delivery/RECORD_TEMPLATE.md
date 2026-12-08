# Delivery: <task-id>

Copy to `.agents/runs/<task-id>.md` when the task starts. Each gate fills its row before the next gate starts. `scripts/check_delivery.ps1 -Record <file>` (or `.sh`) decides whether the delivery is done.

## Request

<the user's request, verbatim>

## Acceptance

- <criterion the review analyst will trace to code and a test>

## Decision

<the architect's decision block, or a link to .agents/plans/<task-id>.md>

## Gates

| Gate | Verdict | Evidence |
| --- | --- | --- |
| architect | <approved, or skipped: small fix inside one boundary> | |
| implement | <done> | |
| test | <passed> | |
| security | <secure, or skipped: no trust boundary changed> | |
| review-analysis | <accepted> | |
| rigorous-review | <accept> | |
| security-review | <no issues, or no critical or high> | |

## Loop log

- <gate> rejected: <reason> -> <implementer> fixed in <commit>
