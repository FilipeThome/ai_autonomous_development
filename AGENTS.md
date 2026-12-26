# ai_autonomous_development

Model-neutral engineering system for Kotlin, Java, React, Rust, Python, and Go. Cursor, Claude, Codex, Copilot, Gemini, and Jules follow this file. Adapter files must not restate it.

## Before coding

Read `memory/memory.md`, `memory/context.md`, `memory/error_patterns.md`, and `memory/cache.md`.

## Orchestration

1. Classify the task: question, small fix, feature, or incident.
2. Size it by the boundaries and stacks it touches: tier S, M, or L. The table is in `.agents/skills/parallel-delivery/SKILL.md`.
3. Large work needs an architecture decision before code. Large work is a new module, a public API, persistence, security, or a cross-stack change. The architect analyzes the requirements and chooses the style and patterns from `.agents/skills/architecture-patterns/`. Security-relevant work gets a threat model from the security engineer first. Tier M and L also need a slice plan in which every file has one owner.
4. A small fix inside an existing boundary does not need a new design.
5. An incident with a log runs diagnostics before the implementer.
6. Tier S has one implementer. Tier M and L have one implementer per slice, each in its own worktree, editing only the files its slice owns. An implementer that needs more returns `split` or `blocked` instead of editing outside its slice. Kotlin stays Kotlin unless the user asks for a port.
7. The integrator merges slices in wave order. A merge conflict sends the plan back to the architect.
8. Run the real test command on the integrated change. When the change touches a trust boundary, the security engineer hunts for vulnerabilities next.
9. The review analyst checks the code against the request, the architecture decision, and itself. Then the final rigorous review and the final security review run on the whole diff. The pipeline, the loop on failure, and the delivery record are in `.agents/skills/autonomous-delivery/SKILL.md`. Stop and re-plan when the boundary is unclear.
10. When a mistake should not recur, add one rule to memory.

Gates are sequential. Only implementers run in parallel, and only on slices whose files do not overlap.

## Engineering practices

Every role (architect, implementers, test engineer, security engineer, reviewer, integrator) follows `engineering-principles`: SOLID, DRY, KISS, YAGNI, separation of concerns, Law of Demeter, tell don't ask, CQS, GRASP, CUPID, and the architecture, testing, security, and collaboration principles, each with an ID that findings cite. The architect and every implementer also apply, through the skills they already read: `ub-mode` (workflow), `clean-code` (SOLID, Clean Architecture, Clean Code), `design-patterns` (Gang of Four and beyond; the implementer picks the pattern), `architecture-patterns` (every style; the architect picks), `twelve-factor` (deployables), and `cybersecurity` (OWASP Top 10:2025, for the security engineer and any trust-boundary change).

## Writing

This applies to every text an agent writes: code comments, commit messages, pull requests, reviews, docs, delivery records, and replies. When Caveman is on, it sets the sentence style of replies only.

Write the way an experienced engineer explains a change to a colleague. Use complete sentences, plain words, and exact technical terms. State what changed, why, and how it was proved. Leave out filler, praise, slogans, and emoji.

Do not use `-`, an en dash, or an em dash as punctuation, and do not write commit or pull request bodies as dash lists. Use a comma, a colon, parentheses, or a new sentence. Reword a compound when it reads naturally without the hyphen. The character stays only where something else requires it: code, commands, flags, paths, identifiers, proper names, quoted text, commit trailers, standard spelling, and Markdown syntax in files.

Existing text changes only when the task already touches it.

## Modes

- ub-mode is on for every code change. Implementers follow `.agents/skills/ub-mode/SKILL.md` inside the gates above. The user can skip it for one message with "skip ub-mode". It never commits or pushes unless the user asks.
- Caveman is off unless `.agents/caveman.local.md` exists. When it does, follow `.agents/skills/caveman/SKILL.md` for reply prose at the level that file names. The user can change the level or say "normal mode" per message. Toggle it with `scripts/set_caveman.ps1 -Level lite|full|ultra|off` or `scripts/set_caveman.sh <level>`.

## Stacks

Kotlin, Java, React, Rust, Python, and Go are first-class. Copy a template to the target application root as `AGENTS.md`:

- `stacks/kotlin/AGENTS.template.md`
- `stacks/java/AGENTS.template.md`
- `stacks/react/AGENTS.template.md`
- `stacks/rust/AGENTS.template.md`
- `stacks/python/AGENTS.template.md`
- `stacks/go/AGENTS.template.md`

Those templates are not contracts for this repository. Build and test commands live there.

## Definition of done

- The change compiles
- The real test command passes
- Architecture is clean
- Memory rules hold
- The review analyst accepts, the rigorous review says `Verdict: accept`, and the security review has no critical or high finding
- `scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md` passes

## Commands

```powershell
powershell -File scripts/validate_framework.ps1
powershell -File scripts/run_delivery.ps1 -Task "<task>"
powershell -File scripts/run_delivery.ps1 -Task "<task>" -Plan .agents/plans/<task-id>.md
powershell -File scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md
powershell -File scripts/set_caveman.ps1 -Level full
powershell -File scripts/sync_hosts.ps1
powershell -File scripts/setup_hooks.ps1
powershell -File scripts/install_user.ps1
powershell -File scripts/install_user.ps1 -Check
```

`scripts/install_user.ps1` installs the skills, agents, MCP servers, and RTK hooks for the local user's Claude Code and Cursor. The README explains each step. The git hooks refresh that install after it exists.

`scripts/run_delivery.sh -Task "<task>"` prints the same gates. Add `-LogFile` when the task starts from a log. Add `-Plan` for tier M or L to check ownership and print the waves. `scripts/check_slices.sh`, `scripts/validate_framework.sh`, `scripts/setup_rtk.sh`, `scripts/set_caveman.sh`, and `scripts/install_user.sh` mirror their PowerShell scripts. The scripts print plans. They do not launch a model. After changing a skill or a Claude agent, run `scripts/sync_hosts.ps1` or `scripts/sync_hosts.sh` to regenerate `.grok/skills/` and `.gemini/agents/`. After `scripts/setup_hooks.ps1`, the git pre-commit hook does this and runs both validators on every commit.

## Models

Use the host's selected model. Do not hardcode a vendor. Use the host's strongest model for architecture and review.

## Token spend

Read `memory/cache.md` before scanning the repo or repeating a command. When `rtk` is on PATH, shell output goes through RTK. The Cursor hook rewrites those commands and leaves them unchanged when RTK is absent. Keep this file and `memory/` stable so prompt caches can hit. Do not paste logs or secrets into memory.

## Boundaries

- No secrets in git. Tokens stay in the environment.
- Context7 queries stay free of secrets and private source.
- Do not add a sample application to this repository.
- The decision record is `docs/architecture.md`.
