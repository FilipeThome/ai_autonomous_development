---
name: security-review
description: Final security review of a diff (branch changes or uncommitted changes) that reports findings as a severity table and never fixes them. Ported from the review-security settings so it runs on every host. Use as the last gate of every delivery, and when the user asks for /review-security or a security review of a branch, PR, or local changes.
disable-model-invocation: true
---

# Security review

Review only. Do not fix findings and do not rerun unless the user asks.

On a host that ships its own `security-review` subagent (Cursor or Grok Build desktop), launch exactly one with the prompt below. Otherwise the `security-engineer` runs it with `.agents/skills/cybersecurity/SKILL.md`.

## Diff

- Default: `branch changes`, the branch against its merge-base with the base branch, including committed, staged, and unstaged changes. Infer the base branch (`main` or `master`); name it only when the branch was cut from another one.
- `uncommitted changes` when the user asks for local, dirty, or not-yet-committed changes only.
- For a named PR or branch, check it out first. If git refuses because local work would be overwritten, say so and ask before stashing.

```text
Full Repository Path: <absolute repository path>
Diff: branch changes | uncommitted changes
Base Branch: <only when known and not the default>
Custom Instructions: <only when the user gave some>
```

Compute the diff with `git merge-base` and `git diff` when running without a host subagent.

## Method

Every changed line of code, configuration, dependency, and infrastructure is in scope. Map each finding to an OWASP Top 10:2025 category (or API, LLM, or Agentic ID) from the `cybersecurity` references. Trace each finding: location, attack, impact. An untraced suspicion is not a finding.

If the review fails because it was invoked wrong (missing path or diff, wrong shape), fix the invocation and retry once. Any other failure: retry once with the same prompt. If it fails again, stop and report the error.

## Reply

- Empty diff: one sentence saying there was nothing to review.
- No issues: `Security review found no issues`.
- Issues: `Security review found <n> findings`, then one table sorted by severity, highest first:

| Severity | Location (file:line) | Finding |
| --- | --- | --- |
| critical, high, medium, or low | `path:line` | OWASP id — attack — impact |

In the delivery pipeline, the gate passes only with no critical or high finding.
