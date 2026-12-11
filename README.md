# ai_autonomous_development

Autonomous engineering system for Kotlin, Java, React, Rust, Python, and Go. One contract drives Grok Build (formerly Cursor), Claude, Codex, Copilot, Gemini, Jules, and Windsurf. The host model does the work. This repository tells it how.

Kotlin stays a primary stack: null safety, structured concurrency, constructor injection, and clean-architecture boundaries. Java, React, Rust, Python, and Go sit beside it. No stack is ported to another unless you ask.

This repository is the framework, not a sample application. The contract is [`AGENTS.md`](AGENTS.md). This README is the operator guide: features, daily use, and configuration. The decision record is [`docs/architecture.md`](docs/architecture.md).

**Author:** Filipe de Brito Thomé

## Features

| Feature | What it gives you |
| --- | --- |
| One contract | `AGENTS.md` is the full policy. Adapter files only route to it. |
| Automatic delivery pipeline | Seven gates run in order without pausing: architect, implementers, tests, security engineer, review analyst, rigorous review, and security review. Each gate writes its verdict to a delivery record; a failure loops back to the owning implementer; `check_delivery` decides when the work is done. |
| Parallel implementers | Work is sized tier S, M, or L. Tier M and L split into slices with disjoint file ownership, one implementer per slice in its own worktree, merged wave by wave. |
| Six stacks | Kotlin and Spring Boot, Java and Spring Boot, React, Rust, Python, and Go, each with a skill, an engineer agent, editor rules, and a copyable template. |
| Skills | Procedures live only in `.agents/skills/`. Routing files name which one to read. |
| One-gate agents | Claude, Copilot, and Gemini each have an architect, six stack engineers, an integrator, a test engineer, a security engineer, a reviewer (review analyst and final rigorous review), and diagnostics. |
| Incident path | A log or a failing command is diagnosed before anyone edits, then fixed with a regression test. |
| Playbooks | Ticket intake, behavior-preserving refactor, diagnostics, self-healing, and learning. |
| ub-mode | Every code change follows First Make it Work, Then Make it Right, then Practice: TDD, root-cause fixes, behavior tests, and CRAP, duplication, and mutation gates. On by default. |
| Optional caveman | Short, dense replies that keep code, paths, and commands exact. Off by default; one command per clone turns it on at `lite`, `full`, or `ultra`. |
| Architecture catalog | Every architecture style (layered, hexagonal, clean, modular monolith, microservices, event-driven, space-based, serverless, cell-based, and more) and over 100 integration, data, resilience, security, and migration patterns. The architect analyzes requirements and decides. |
| Code pattern catalog | All 23 Gang of Four patterns plus enterprise, functional, concurrency, error-handling, testing, and React patterns, with Kotlin, Java, and React idioms. The implementer decides. |
| Engineering principles | One catalog every role follows, each principle with an ID: SOLID, DRY, KISS, YAGNI, separation of concerns, Law of Demeter, tell don't ask, CQS, GRASP, CUPID, fail fast, make illegal states unrepresentable, plus architecture, testing, security, and collaboration principles. Findings cite the ID, and a fixed order resolves tensions between principles. |
| Uncle Bob standards | SOLID, Clean Architecture, Clean Code, and component principles, applied with ub-mode on every change. |
| Twelve-Factor | The twelve factors plus API first, telemetry, and security, mapped to Spring Boot and React. |
| Security engineer | Threat models and a security gate based on OWASP Top 10:2025, the API, LLM 2026, and Agentic 2026 Top 10 lists, and ASVS 5.0. |
| Strict review | A code-review stage and an OWASP Top 10:2025 security-review stage. Accept requires both to pass. |
| Review analyst | Checks the code against your request, the architect's decision, the tests, and itself. Every acceptance criterion must trace to code and a test. |
| Final security review | The `review-security` setting ported to every host: the whole branch diff, a severity table, no automatic fixes. |
| Every host in sync | Generated adapters for Grok Build (`.grok/skills/`) and Gemini CLI (`.gemini/agents/`), plus RTK hooks for Cursor, Claude, Grok Build, and Gemini. |
| Automation | A versioned pre-commit hook regenerates the adapters and runs both validators; GitHub Actions runs them on Ubuntu and Windows for every push and pull request. |
| Token economy | Durable memory, a short fact cache, a stable prompt prefix, and optional RTK shell compression. |
| Live docs and UI checks | Context7 for current library APIs. Playwright for flows a person can click through. |
| Framework check | `scripts/validate_framework.ps1` and `scripts/validate_framework.sh` fail when the contract, skills, agents, adapters, MCP pins, or hooks drift. |

Scripts print a plan. They do not launch a model, and nothing in this repo names a vendor or an `AI_RUNNER`.

## Prerequisites

- A host that reads `AGENTS.md`: Grok Build (desktop, formerly Cursor, or TUI), Claude Code, Codex, Copilot, Gemini CLI, Jules, or Windsurf.
- PowerShell for `scripts/*.ps1` on Windows. Bash for the `scripts/*.sh` twins on Git Bash, macOS, or Linux.
- Python 3 for `scripts/validate_framework.sh` and the caveman note compactor. On Windows the pre-commit hook runs the PowerShell validator when Python is missing.
- Node.js on `PATH` so `npx` can start the MCP servers.
- Git with `git worktree` for tier M or L work, where each parallel implementer gets its own worktree.
- Optional: [Rust Token Killer](https://github.com/rtk-ai/rtk) on `PATH`. The hooks no-op until `rtk` exists. Confirm the binary with `rtk gain` so it is Rust Token Killer and not the unrelated Rust Type Kit package.

## Quick start

Open this repository in the host. The rules, skills, and MCP config are already wired.

Enable the git hooks once per clone. Every commit then regenerates the Grok and Gemini adapters and runs the validators:

```powershell
powershell -File scripts/setup_hooks.ps1
```

Validate the framework:

```powershell
powershell -File scripts/validate_framework.ps1
```

Print the gates for a task:

```powershell
powershell -File scripts/run_delivery.ps1 -Task "describe the change"
```

An incident starts from the log:

```powershell
powershell -File scripts/run_delivery.ps1 -Task "describe the failure" -LogFile .\failure.log
```

Work across several boundaries starts from a slice plan. This checks the plan and prints the waves and worktree commands:

```powershell
powershell -File scripts/run_delivery.ps1 -Task "describe the change" -Plan .agents/plans/<task-id>.md
```

Check that a delivery passed every gate:

```powershell
powershell -File scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md
```

`scripts/run_delivery.sh` takes the same `-Task`, `-LogFile`, `-Plan`, and `-Record` (`--task`, `--log-file`, `--plan`, and `--record` also work). Diagnostics is gate 0 only when a log path is set.

Check RTK:

```powershell
powershell -File scripts/setup_rtk.ps1
powershell -File scripts/setup_rtk.ps1 -Apply
```

`-Apply` runs `rtk init` for this project and exits with an error when the binary is missing. Restart the agent after init.

## How to use it

Tell the host the outcome in plain language. It classifies the task, then walks the gates.

| You are doing | What happens |
| --- | --- |
| Asking a question | The agent answers and stops. No design gate, no edit. |
| A small fix inside one existing boundary | Implementation, tests, security when a trust boundary changed, review analysis, rigorous review, and security review. The architect gate is skipped. |
| A feature, a new module, a public API, persistence, security, or a cross-stack change | The full pipeline. The architect analyzes the requirements and chooses the style and patterns; code starts after the decision is `approved`. |
| Work across two or more independent boundaries | Tier M or L. The architect returns a slice plan, implementers run in parallel on their own files, and the integrator merges. |
| A red command, a CI log, or a stack trace | Diagnostics states one root cause, then the implementer applies the smallest fix and a regression test. |
| A refactor | Structure changes only while a behavior-preserving test is already green. |
| A code review or a security review | Review only, with `rigorous-review` or `security-review` (`/review-security`). The agent does not edit the change under review. |

Examples you can paste to the agent:

```text
Add a Kotlin endpoint that creates an order. Keep the existing module boundaries.
```

```text
This command failed. Diagnose it, fix the cause, and add a regression test.
powershell -File scripts/validate_framework.ps1
```

```text
Review the current diff. Run the code-review stage, then the security-review stage.
```

```text
Add order creation across the Kotlin service and the React form. Size it, split it into slices, and run the implementers in parallel.
```

In Claude Code, `/deliver` follows `AGENTS.md` and `.agents/skills/autonomous-delivery/SKILL.md`. `/devin` follows the same command and keeps the gates sequential. Only implementers of one wave run in parallel.

### Definition of done

- The change compiles.
- The real test command for that stack passes.
- Architecture boundaries hold.
- Memory rules hold.
- The security engineer finds no critical or high vulnerability.
- The review analyst accepts, the rigorous review says `Verdict: accept`, and the security review has no critical or high finding.
- `scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md` passes.

A repeated mistake becomes one sentence in `memory/memory.md` and one pattern in `memory/error_patterns.md`.

### Use it in an application

This repo has no sample app. Copy the system into the application you want the agent to build.

Copy these into the application (or the monorepo root):

- `memory/` including `memory/cache.md`
- `.agents/skills/`
- `scripts/check_slices.ps1` and `scripts/check_slices.sh` when work will run with parallel implementers. Plans go in `.agents/plans/`.
- `scripts/check_delivery.ps1` and `scripts/check_delivery.sh`. Delivery records go in `.agents/runs/`.
- `scripts/sync_hosts.*`, `scripts/setup_hooks.*`, and `.githooks/` to keep the Grok and Gemini adapters generated and validated on commit.
- `.cursor/mcp.json`, `.mcp.json`, and `.vscode/mcp.json`
- `.cursor/hooks.json` and `.cursor/hooks/rtk-rewrite.ps1` when shell output should be compressed in Cursor
- `.claude/hooks/rtk-rewrite.ps1` and the hook block in `.claude/settings.json` when using Claude Code
- `.cursor/rules/` for Cursor and Grok Build desktop, `.grok/skills/` for Grok Build TUI, `.github/` for Copilot, `.claude/` for Claude Code, `.gemini/` (settings, agents, hooks) for Gemini CLI

Then copy one stack template to that application's root and name it `AGENTS.md`:

- `stacks/kotlin/AGENTS.template.md`
- `stacks/java/AGENTS.template.md`
- `stacks/react/AGENTS.template.md`

Those templates are not contracts while they still live under `stacks/`. In a monorepo, put the template next to the app. The nearest `AGENTS.md` wins, and its build and test commands are the ones to run. The framework contract can stay at the monorepo root; the app template sits closer to the code.

Replace the facts in `memory/cache.md` with facts about that application. Keep the cache under 40 lines. Leave tokens out of git.

## How a change is delivered

The orchestrator runs every gate in order, automatically, without waiting for you between gates. Each implementer writes only the files its slice owns. Every gate writes its verdict to the delivery record `.agents/runs/<task-id>.md` (template: `.agents/skills/autonomous-delivery/RECORD_TEMPLATE.md`). A failure goes back to the implementer that owns the file, and gates 3 to 7 run again on the fixed code; after three failed loops of one gate the work stops as `blocked`. The delivery is done when `scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md` passes.

0. **Diagnostics**, only when the task includes a log or a failing command. Read `ai/observability/diagnostics.md` and `.agents/skills/diagnostics-self-heal/SKILL.md`.
1. **Architect**, except for a question or a small fix inside an existing boundary. Reply shape is in `.agents/skills/architecture-review/SKILL.md`. The reply sizes the work as tier S, M, or L, and includes a slice plan for M and L. `changes required` or a rejected plan stops the work.
2. **Implement** with `kotlin-engineer`, `java-engineer`, `react-engineer`, `rust-engineer`, `python-engineer`, or `go-engineer`. Existing Kotlin stays Kotlin unless you ask for a port. For tier M or L, one implementer per slice runs in parallel. See [Parallel implementers](#parallel-implementers).

   **Integrate**, tier M or L only. The `integrator` checks each slice branch and merges wave by wave. It does not edit code.
3. **Test** with the command in the target application's `AGENTS.md`, on the merged branch when there are slices. This framework's command is `powershell -File scripts/validate_framework.ps1`.
4. **Security**. The `security-engineer` hunts vulnerabilities in the diff, dependencies, and configuration with `.agents/skills/cybersecurity/SKILL.md`, when a trust boundary changed. A critical or high finding goes back to the implementer.
5. **Review analysis**. The `reviewer` checks the code against your request, the architect's decision, the tests, and itself (`.agents/skills/review-analysis/SKILL.md`). Every acceptance criterion must trace to code and a test.
6. **Rigorous review**. The `reviewer` runs `.agents/skills/rigorous-review/SKILL.md`: code-review stage, then security-review stage. Needs `Verdict: accept`.
7. **Security review**. The `security-engineer` (or the host's own `security-review` subagent on Cursor or Grok Build) runs `.agents/skills/security-review/SKILL.md` on the whole branch diff and reports a severity table. Passes with no critical or high finding.

Gates 6 and 7 always run, even when gate 4 was skipped.

Use the host's strongest model for architecture and review. Use the host's selected model for everything else. Do not hardcode a vendor.

## Parallel implementers

The implement gate scales with the size of the work. Architecture, tests, and review do not fan out.

| Tier | When | Implementers |
| --- | --- | --- |
| S | One boundary, one stack | 1 |
| M | Two or three independent boundaries, or two stacks | 2 to 3 |
| L | Four or more boundaries, or a new contract shared by several boundaries | 3 to 5 |

1. The architect writes `.agents/plans/<task-id>.md` from `.agents/skills/parallel-delivery/PLAN_TEMPLATE.md`. Each slice names its `Agent`, the globs it `Owns`, and the slices it `Depends` on.
2. `scripts/check_slices.ps1 -Plan <plan>` rejects overlapping ownership, unknown or cyclic dependencies, and more slices than the tier allows.
3. Hot files (build files, lockfiles, configuration, migrations, registries, shared DTOs and ports) belong to one `contract` slice. It runs alone in wave 1 and merges first.
4. Each slice runs in its own worktree on `agent/<task-id>/<slice>`. `-Waves` prints the waves and the `git worktree add` commands.
5. An implementer that finds its slice too large replies `split` with disjoint sub-slices. One that needs a file outside its slice replies `blocked` and does not edit it. The orchestrator amends the plan and checks it again.
6. The integrator runs `check_slices -Slice <slice>` on each branch and merges wave by wave. A conflict means the plan was wrong, so it goes back to the architect.
7. Tests and review run once on the merged branch. `check_slices -Owner <path>` names the slice that fixes a failure.

```powershell
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md -Waves
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md -Slice <slice> -Base <integration-branch>
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md -Owner <path>
```

`scripts/check_slices.sh` takes the same arguments.

### Plan file

The plan is committed on the integration branch before any worktree exists, so every implementer reads the same version.

```markdown
# Plan: order-create

Base: feature/order-create
Tier: M

## Slice: contract
Agent: kotlin-engineer
Owns: order-api/src/main/kotlin/com/acme/order/port/**, build.gradle.kts, src/main/resources/db/migration/**
Depends: -
Goal: Add the CreateOrder port, its DTOs, the migration, and the dependency.

## Slice: order-service
Agent: kotlin-engineer
Owns: order-core/src/**
Depends: contract
Goal: Implement the CreateOrder use case behind the port.
```

- `Owns` is a comma-separated list of globs. `*` and `**` both match across directories.
- Two globs whose fixed prefixes nest, such as `web/src/**` and `web/src/order/**`, count as overlapping. Give slices distinct directories.
- `Agent` is `kotlin-engineer`, `java-engineer`, `react-engineer`, `rust-engineer`, `python-engineer`, `go-engineer`, or `diagnostics`. `Depends` is `-` or a list of slice names.
- A `contract` slice, when present, must run alone in wave 1.

The full example is `.agents/skills/parallel-delivery/PLAN_TEMPLATE.md`.

### Implementer replies

Each implementer ends with exactly one line:

```text
done: <slice> — tests run: <command> — result: green
split: <slice> -> <sub-slice>: <globs>; <sub-slice>: <globs> — reason: <why>
blocked: <slice> — needs: <path> — owner: <slice | none> — reason: <why>
```

| Reply | What the orchestrator does |
| --- | --- |
| `done` | Hands the branch to the integrator when the whole wave is done. |
| `split` | Replaces the slice with sub-slices whose globs are disjoint subsets of the parent's. One level only, within the tier ceiling. At the ceiling, the slice keeps going alone. |
| `blocked` on an unowned path | Adds the path to that slice, checks the plan again, and resumes it. |
| `blocked` on a path another slice owns | Adds a follow-up slice that depends on the owner and runs in the next wave. |

The plan is committed again and `check_slices` runs after every `split` or `blocked`.

### Starting implementers per host

| Host | How each slice gets its own worktree |
| --- | --- |
| Claude Code | Start each implementer subagent with worktree isolation and run the wave's subagents in parallel. |
| Cursor, Codex, Copilot, and the others | Run the `git worktree add` commands that `-Waves` prints, then open one agent per worktree. |

Remove the worktrees with `git worktree remove` after the reviewer accepts.

## Stacks

| Stack | Skill | Copy into an app as `AGENTS.md` | Test command in the template |
| --- | --- | --- | --- |
| Kotlin and Spring Boot | `.agents/skills/kotlin-spring/SKILL.md` | `stacks/kotlin/AGENTS.template.md` | `gradlew.bat test` or `./gradlew test` |
| Java and Spring Boot | `.agents/skills/java-spring/SKILL.md` | `stacks/java/AGENTS.template.md` | `mvn -q test`, or the Gradle test task the repo already has |
| React | `.agents/skills/react-frontend/SKILL.md` | `stacks/react/AGENTS.template.md` | The package manager that matches the lockfile: `npm test` and `npm run build` |
| Rust | `.agents/skills/rust-backend/SKILL.md` | `stacks/rust/AGENTS.template.md` | `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test` |
| Python | `.agents/skills/python-backend/SKILL.md` | `stacks/python/AGENTS.template.md` | The repository's linter and type checker, then `pytest` |
| Go | `.agents/skills/go-backend/SKILL.md` | `stacks/go/AGENTS.template.md` | `gofmt -l .`, `go vet ./...`, `go test -race ./...` |

JVM module boundaries are shared in `.agents/skills/jvm-clean-architecture/REFERENCE.md`. Domain stays free of Spring, JPA, and HTTP. Application owns use cases and the unit of work. Infrastructure owns persistence and clients. API maps transport and status codes. Follow the split the target repo already has.

Kotlin rules the agent will enforce: no `!!`, no `runBlocking` on a request path, no `GlobalScope`, constructor injection, JUnit 5, MockK, and `runTest`. Run `detekt` or `ktlintCheck` only when that Gradle task already exists.

Java rules: the Java version from the build file (21 only when the build has not chosen), constructor injection, records for DTOs, JUnit 5, and AssertJ when it is already on the classpath.

Rust rules: expected failures return `Result` with typed errors, no `unwrap` or `expect` on outside values, borrow before cloning, newtypes and exhaustive `match`, no `unsafe` without a `// SAFETY:` comment, no blocking on the async runtime, no lock held across `.await`, and no detached task.

Python rules: the package manager and Python version the repository already has, type hints on every signature, frozen dataclasses or pydantic models instead of untyped dicts, specific exceptions with no bare `except`, no mutable default arguments, no blocking call inside `async def`, child tasks in a `TaskGroup`, and pytest.

Go rules: every error checked, wrapped with `%w`, and compared with `errors.Is` or `errors.As`; `context.Context` first and passed down; small consumer-defined interfaces; no package-level mutable state; every goroutine with an owner and an exit path; timeouts on HTTP clients and servers; table-driven tests run with `-race`.

React rules: function components, the framework already in `package.json`, TypeScript kept when `tsconfig.json` exists, one server-state library, derived data computed during render, React Testing Library, and Playwright for a click-through flow.

## Skills

Skills stay in `.agents/skills/` only. They are not copied into `.claude/skills/`, so Cursor does not load each skill twice. Each `SKILL.md` sets `name`, `description`, and `disable-model-invocation: true`. That flag stops Claude Code from auto-loading the skill. The agent reads the file when `CLAUDE.md`, a Cursor rule, or a Copilot instruction names it.

| Skill | When to read it |
| --- | --- |
| `kotlin-spring` | Kotlin, Gradle Kotlin DSL, coroutines, Spring Kotlin |
| `java-spring` | Java, Maven or Gradle, Spring Java |
| `react-frontend` | React components, hooks, Vite or Next |
| `architecture-review` | Large work, before code |
| `parallel-delivery` | Tier M or L, a `split` or `blocked` reply, or merging slices |
| `autonomous-delivery` | A ticket, the test gate, or the review gate |
| `diagnostics-self-heal` | A failing command, a CI log, or a stack trace |
| `token-economy` | Repeated scans, shell output, cache, memory, or RTK |
| `rigorous-review` | A code review or a security review, any language |
| `ub-mode` | Every code change. On by default |
| `caveman` | `.agents/caveman.local.md` exists, or the user asks for brief replies |
| `engineering-principles` | Every gate. `PRINCIPLES.md` has each principle's ID, rule, how to apply it, the violation signal reviewers cite, and how to resolve tensions |
| `architecture-patterns` | Architecture gate. `STYLES.md` has every style, a quality-attribute matrix, and requirement signals; `CATALOG.md` has the patterns. The architect decides |
| `design-patterns` | Every implement gate. `GOF.md` has the 23 Gang of Four patterns; `BEYOND_GOF.md` the rest and the anti-patterns. The implementer decides |
| `clean-code` | Every code change: SOLID, Clean Architecture, Clean Code, component principles |
| `twelve-factor` | Deployable services and frontends |
| `cybersecurity` | Threat model and security gate; `OWASP_TOP10_2025.md`, `API_AND_AI.md` |
| `review-analysis` | Review analyst gate: request vs decision vs code vs tests |
| `security-review` | Final gate of every delivery, or /review-security: severity table, no fixes |

The architect reaches these through `architecture-review`; the implementers through their stack skill (`kotlin-spring`, `java-spring`, `react-frontend`); the reviewer through `autonomous-delivery` and `rigorous-review`. No agent file needs to name them.

`rigorous-review` reads `CODE_REVIEW.md`, then `SECURITY_REVIEW.md`. `LANGUAGE_HAZARDS.md` is read only for languages present in the diff. `MARKET_PATTERNS.md` maps the attack surface to OWASP Top 10:2025, and the reply lists the categories touched. A blocker or a major fails that stage. `Verdict: accept` requires both stages to pass. Findings use `path:line — blocker | major — rule — why it fails — required change`.

## Modes

### ub-mode (on)

`.agents/skills/ub-mode/SKILL.md` is the way an implementer changes code, inside the gates. It comes from [unclebob/ub-mode](https://github.com/unclebob/ub-mode) (MIT), with a section for this repository.

1. First Make it Work: smallest edit, data shape first, failing test first, subtract before adding, illegal states unrepresentable, validation at the boundary, idempotent operations.
2. Then Make it Right: root cause, small verified units, behavior tests, CRAP under 10, duplication under 0.8, mutation survivors killed, refactors that pin behavior first.
3. Practice: an action log in the final reply, a small main context, worktree cleanup, and small ordered commits.

| Gate | Kotlin and Java | React and TypeScript |
| --- | --- | --- |
| CRAP under 10 | JaCoCo or Kover with complexity, or detekt | Jest or Vitest coverage with ESLint `complexity` |
| Duplication | PMD CPD | jscpd |
| Mutation | PIT | Stryker |

The agent uses the tool the target repo already runs and reports a missing one instead of adding it mid-task. Say "skip ub-mode" to turn it off for one message. Commits and pushes happen only when you ask; that rule wins over Practice.

### Caveman (optional)

`.agents/skills/caveman/SKILL.md` shortens reply prose. Code, URLs, paths, identifiers, numbers, and real risks stay exact. It does not change gates, verdicts, commit messages, or files.

```powershell
powershell -File scripts/set_caveman.ps1 -Level full    # lite | full | ultra | off | status
```

```bash
scripts/set_caveman.sh full    # lite | full | ultra | off | status
```

The script writes `.agents/caveman.local.md`, which `AGENTS.md` reads, and `.cursor/rules/caveman.local.mdc` for Cursor. Both are gitignored, so the choice stays in your clone. Start a new chat after switching. Per message, ask for "caveman ultra" or "normal mode". See `.agents/skills/caveman/README.md` for the note compactor.

## Agents

Delegate one gate. Implementation, tests, and review never run in parallel on the same change. Implementers of one wave run in parallel on disjoint slices.

| Gate | Claude (`.claude/agents/`) | Copilot (`.github/agents/`) |
| --- | --- | --- |
| Architecture, before code on large work | `architect.md` | `architect.agent.md` |
| Kotlin | `kotlin-engineer.md` | `kotlin-engineer.agent.md` |
| Java | `java-engineer.md` | `java-engineer.agent.md` |
| React | `react-engineer.md` | `react-engineer.agent.md` |
| Rust | `rust-engineer.md` | `rust-engineer.agent.md` |
| Python | `python-engineer.md` | `python-engineer.agent.md` |
| Go | `go-engineer.md` | `go-engineer.agent.md` |
| Merge slices, tier M or L | `integrator.md` | `integrator.agent.md` |
| Tests | `test_engineer.md` | `test-engineer.agent.md` |
| Security: threat model, vulnerability gate, final security review | `security-engineer.md` | `security-engineer.agent.md` |
| Review analysis, then final rigorous review | `reviewer.md` | `reviewer.agent.md` |
| Incident, before the implementer | `diagnostics.md` | `diagnostics.agent.md` |

Gemini CLI gets the same agents in `.gemini/agents/`, generated from the Claude files by `scripts/sync_hosts.*`; read-only agents keep read-only tools there.

The architect, the security engineer, and the reviewer do not edit application code. The integrator merges and does not edit code. The test engineer runs the suite and returns failures. Stack engineers are the only writers, each inside its own slice.

Claude commands live in `.claude/commands/`:

| Command | Effect |
| --- | --- |
| `/deliver` | Run the full pipeline from `.agents/skills/autonomous-delivery/SKILL.md`: architect, implement, test, security, review analysis, rigorous review, security review, with a delivery record. |
| `/devin` | The same delivery path, with the gates kept sequential and only same-wave implementers in parallel. |

## Playbooks

Short procedures under `ai/`. The skills are the full version. These files are the checklist the validator requires to stay substantive.

| Playbook | Use it when |
| --- | --- |
| `ai/tickets/ticket_processor.md` | Turning a ticket into one stack, one boundary, and the smallest change. |
| `ai/refactoring/auto_refactor.md` | Renaming structure while a behavior-preserving test stays green. A new module or dependency stops the refactor and becomes a feature. |
| `ai/observability/diagnostics.md` | Capturing the failing command and naming one root cause. |
| `ai/observability/self_healing.md` | Applying the smallest fix, adding a regression test, and recording the pattern. |
| `ai/memory/learning_system.md` | Promoting a repeated mistake into one memory rule. Stack-wide lessons move into the matching skill only when every future change in that stack should follow them. |

## Configuration

The files below are already set for this repository. Copy the same set into a target application, then point that app's `AGENTS.md` at its own build and test commands.

### Hosts

| Host | How it loads the contract | What else to keep |
| --- | --- | --- |
| Grok Build desktop (formerly Cursor) | `AGENTS.md`, plus `.cursor/rules/orchestrator.mdc` (`alwaysApply: true`) | Glob rules, `rigorous-review.mdc`, `ub-mode.mdc`, `security.mdc`, `.cursor/hooks.json`, `.cursor/mcp.json` |
| Grok Build TUI | Reads `AGENTS.md` and `CLAUDE.md` in every directory from the repo root down | `.grok/skills/` routers (generated), hooks from `.claude/settings.json` and `.cursor/hooks.json`. It ignores `.mdc` rules, so policy stays in `AGENTS.md` |
| Claude Code | `CLAUDE.md` imports `AGENTS.md` and indexes skills and subagents | `.claude/agents/`, `.claude/commands/`, `.claude/settings.json`, `.mcp.json` |
| Codex | Reads `AGENTS.md` and discovers `.agents/skills/` | Skills only; do not restate the contract |
| Copilot | `.github/copilot-instructions.md` points at `AGENTS.md` | `.github/instructions/`, `.github/agents/`, `.vscode/mcp.json` |
| Gemini CLI | `.gemini/settings.json` sets `context.fileName` to `AGENTS.md` | Discovers `.agents/skills/` natively; subagents in `.gemini/agents/` (generated from `.claude/agents/`). There is no `GEMINI.md` |
| Jules | Reads `AGENTS.md` | No extra adapter in this repo |
| Windsurf | Reads `AGENTS.md` | No extra adapter in this repo |

Cursor rules are path-scoped so a Kotlin file does not pull React rules:

| Rule | Applies |
| --- | --- |
| `.cursor/rules/orchestrator.mdc` | Every chat. One line: follow `AGENTS.md`. |
| `.cursor/rules/kotlin-spring.mdc` | `**/*.{kt,kts}` |
| `.cursor/rules/java.mdc` | `**/*.java` |
| `.cursor/rules/react.mdc` | `**/*.{tsx,jsx}` |
| `.cursor/rules/rigorous-review.mdc` | When you ask for a review. It is not `alwaysApply`, and it has no file glob. |

Copilot path instructions match those stacks: `.github/instructions/kotlin.instructions.md` (`**/*.kt,**/*.kts`), `java.instructions.md` (`**/*.java`), `react.instructions.md` (`**/*.{tsx,jsx}`), `rust.instructions.md` (`**/*.rs`), `python.instructions.md` (`**/*.py`), and `go.instructions.md` (`**/*.go`). Cursor has the matching glob rules `rust.mdc`, `python.mdc`, and `go.mdc`.

### MCP

Context7 and Playwright are enabled with no token, in three files because the hosts read different shapes:

| File | Key | Hosts |
| --- | --- | --- |
| `.cursor/mcp.json` | `mcpServers` | Cursor |
| `.mcp.json` | `mcpServers` | Claude Code and other hosts that read the repo MCP file |
| `.vscode/mcp.json` | `servers` | VS Code and Copilot |

Both servers are pinned. Do not switch them to `@latest`.

- Context7 is `npx -y @upstash/context7-mcp@4.1.1`. Use it for a current Spring, Gradle, React, or Jakarta API. Queries stay free of secrets and private source.
- Playwright is `npx -y @playwright/mcp@0.0.82`. Use it for a React flow a person can click through.

GitHub stays optional. `mcp/optional.github.json` calls `https://api.githubcopilot.com/mcp/` with `Authorization: Bearer ${env:GITHUB_PERSONAL_ACCESS_TOKEN}`. Enable it only after that variable is set in the environment:

1. Set `GITHUB_PERSONAL_ACCESS_TOKEN` in the environment. `.env.example` names the variable and ships with an empty value.
2. Merge the `github` server from `mcp/optional.github.json` into the MCP file your host reads.
3. Keep the token out of git. `.gitignore` ignores `.env` and `.env.*` except `.env.example`.

The validator rejects MCP files that contain a token-shaped string or `@latest`.

### Grok Build and Gemini adapters

`.agents/skills/` and `.claude/agents/` are the sources. `scripts/sync_hosts.ps1` (or `.sh`) generates a router per skill in `.grok/skills/` for Grok Build and a subagent per Claude agent in `.gemini/agents/` for Gemini CLI. Read-only agents keep read-only tools there. Run it after changing a skill or an agent; validation fails when the generated files drift. Do not edit the generated files.

### User-level install (Claude Code and Cursor)

The files above apply only while this repository is open. To use the skills, agents, and MCP servers in every project on this machine, run once:

```powershell
powershell -File scripts/install_user.ps1
powershell -File scripts/install_user.ps1 -Keep caveman   # keep a non-linked ~/.claude/skills/caveman from another installer
powershell -File scripts/install_user.ps1 -Check          # report drift, exit 1, write nothing
```

`bash scripts/install_user.sh` (`--check`, `--keep`) does the same on macOS or Linux and hands off to the PowerShell script under Git Bash.

| Resource | Claude Code | Cursor |
| --- | --- | --- |
| Every `.agents/skills/<name>` with a `SKILL.md` | Junction (symlink off Windows) in `~/.claude/skills/` | Junction in `~/.cursor/skills/` |
| `.claude/agents/*.md` | Copy in `~/.claude/agents/<name>.md`, skill paths rewritten to `~/.claude/skills/` | Copy in `~/.cursor/agents/<name>.md` with `model: inherit`, `readonly: true` when the agent has no Edit or Write, skill paths rewritten to `~/.cursor/skills/` |
| `.mcp.json` servers | `claude mcp add -s user` | Merged into `~/.cursor/mcp.json`; an existing server with the same name is kept |
| RTK hook | `rtk init -g --hook-only --auto-patch` when `rtk hook claude` is missing | `rtk init -g --agent cursor --hook-only --auto-patch` when `rtk hook cursor` is missing; an older relative `rtk-rewrite` hook beside it is removed |

Skills are links, so skill edits reach both hosts at once. Agents are copies that carry an `Installed by scripts/install_user.ps1` marker; the script rewrites only files with that marker, and moves any other file with the same agent `name` to `~/.claude/backups/ai_autonomous_development-<time>/` first. A real skill directory in the way is backed up the same way, unless `-Keep` names it. `~/.claude/ai_autonomous_development.json` records the clone and the keep list.

Project files still win inside this repository: Claude Code and Cursor both prefer project agents over user agents with the same name. The project RTK hooks and the user RTK hooks are idempotent: each passes a command that already starts with `rtk`.

Cursor does not load `.mdc` rules from `~/.cursor/rules/` in the editor; rules for every project live in Cursor Settings, Rules, User Rules. The repo rules only point at skills, and user-level skills are discovered by their description, so the script installs no rule files.

### Automation

Run once per clone: `powershell -File scripts/setup_hooks.ps1` (or `bash scripts/setup_hooks.sh`). It sets `core.hooksPath` to `.githooks`.

From then on, every `git commit` regenerates `.grok/skills/` and `.gemini/agents/`, stages them, and runs `validate_framework.sh` (when Python is available) and `validate_framework.ps1` (when PowerShell is available). A failing validator stops the commit.

When the user-level install exists, `pre-commit` and `post-merge` also run `scripts/install_user.sh --if-installed`. That refresh adds new skills and agents, removes deleted ones, and relinks everything after the clone moves. It skips a different clone whose recorded path still exists, and it never blocks a commit.

`.github/workflows/validate.yml` runs both validators on Ubuntu and Windows for every push and pull request.

### RTK hooks

[Rust Token Killer](https://github.com/rtk-ai/rtk) compresses shell output before a model reads it.

| Host | Hook |
| --- | --- |
| Cursor / Grok Build | `.cursor/hooks.json` runs `.cursor/hooks/rtk-rewrite.ps1` on `preToolUse` for `Shell` and `Bash`. The Grok Build TUI reads this file and `.claude/settings.json` too. |
| Claude Code | `.claude/settings.json` runs `.claude/hooks/rtk-rewrite.ps1` on `PreToolUse` for `Bash`. |
| Gemini CLI | `.gemini/settings.json` runs `.gemini/hooks/rtk-rewrite.ps1` on `BeforeTool` for `run_shell_command`; on macOS or Linux point it at `bash .gemini/hooks/rtk-rewrite.sh`. |

On macOS or Linux, point the hook commands at the Bash twins: `bash .cursor/hooks/rtk-rewrite.sh` in `.cursor/hooks.json`, and `bash .claude/hooks/rtk-rewrite.sh` in `.claude/settings.json`. Each passes the payload to `rtk hook cursor` or `rtk hook claude`, and prints `{}` when `rtk` is missing.

Both hooks look for `rtk` on `PATH`, then at `%USERPROFILE%\.local\bin\rtk.exe`. Both pass the command through when the binary is missing.

The Cursor hook calls `rtk rewrite` and replaces only the command. It leaves the command unchanged when rewrite fails, when the result is not a single line, or when the command already starts with `rtk`. The Claude hook sends the payload to `rtk hook claude` and lets that binary speak Claude's hook protocol.

On failure, RTK prints a tee path. Store that path in `memory/cache.md` if you must remember the failure. Do not paste the log.

Manual forms when the hook does not run:

| Need | Command |
| --- | --- |
| git status, diff, log | `rtk git …` |
| tests | `rtk test <command>` |
| search | `rtk grep <pattern> <path>` |
| a file | `rtk read <file> -l aggressive` |
| a log | `rtk log <file>` |
| failures only | `rtk err <command>` |
| anything else | `rtk proxy <command>` |

`rtk gain` estimates bash-output savings as bytes/4. It is not the provider invoice. The procedure is `.agents/skills/token-economy/SKILL.md`.

### Memory files

Read these before coding. Leave them unchanged during an unrelated edit so provider prompt caches can reuse the prefix.

| File | What to put there |
| --- | --- |
| `memory/memory.md` | One durable rule per bullet. One sentence an agent can follow next time. |
| `memory/context.md` | Project name and stacks. |
| `memory/error_patterns.md` | A pattern, the rule, and the check that would have caught it. |
| `memory/cache.md` | One `key: value` fact per line. Replace a line when the fact changes. Under 40 lines. No secrets, source, or logs. |

### IntelliJ

The project name inside `.idea/` is `ai_autonomous_development` (`.idea/.name` and `.idea/ai_autonomous_development.iml`). Open the repository as that project.

### Boundaries

- Tokens stay in the environment.
- Context7 queries stay free of secrets and private source.
- Do not add a sample application to this repository.
- Do not add `GEMINI.md`, a script that launches models, or a second copy of the skills under `.claude/skills/`. Parallel implementers are started by the host, not by a script.
- `AGENTS.md` stays at or under 160 lines. Put procedures in skills.

## Commands

```powershell
powershell -File scripts/validate_framework.ps1
powershell -File scripts/run_delivery.ps1 -Task "<task>"
powershell -File scripts/run_delivery.ps1 -Task "<task>" -LogFile .\failure.log
powershell -File scripts/run_delivery.ps1 -Task "<task>" -Plan .agents/plans/<task-id>.md
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md -Waves
powershell -File scripts/setup_rtk.ps1
powershell -File scripts/setup_rtk.ps1 -Apply
powershell -File scripts/set_caveman.ps1 -Level full
powershell -File scripts/check_delivery.ps1 -Record .agents/runs/<task-id>.md
powershell -File scripts/sync_hosts.ps1
powershell -File scripts/sync_hosts.ps1 -Check
powershell -File scripts/setup_hooks.ps1
```

```bash
bash scripts/validate_framework.sh
scripts/run_delivery.sh -Task "<task>"
scripts/run_delivery.sh -Task "<task>" -LogFile ./failure.log
scripts/check_slices.sh -Plan .agents/plans/<task-id>.md -Waves
scripts/setup_rtk.sh --apply
scripts/set_caveman.sh full
scripts/check_delivery.sh -Record .agents/runs/<task-id>.md
scripts/sync_hosts.sh
scripts/sync_hosts.sh --check
scripts/setup_hooks.sh
```

## Layout

| Path | Role |
| --- | --- |
| `AGENTS.md` | Contract for every coding agent |
| `CLAUDE.md` | Claude routing: skill index and subagents |
| `README.md` | This guide |
| `docs/architecture.md` | Accepted decisions |
| `.gemini/settings.json` | Points Gemini CLI at `AGENTS.md` and registers its RTK hook |
| `.gemini/agents/` | Gemini subagents, generated from `.claude/agents/`. Do not edit |
| `.gemini/hooks/rtk-rewrite.ps1`, `.gemini/hooks/rtk-rewrite.sh` | Gemini `BeforeTool` hook that rewrites shell commands through RTK |
| `.grok/skills/` | Grok Build skill routers, generated from `.agents/skills/`. Do not edit |
| `.githooks/pre-commit` | Regenerates adapters and runs both validators on every commit |
| `.github/workflows/validate.yml` | Runs both validators on Ubuntu and Windows in CI |
| `.cursor/rules/` | Cursor rules. Orchestrator always applies; stack rules are glob-scoped |
| `.cursor/hooks.json` | Cursor hook entry |
| `.cursor/hooks/rtk-rewrite.ps1` | Rewrites a shell command through RTK, or leaves it unchanged |
| `.cursor/hooks/rtk-rewrite.sh` | Bash twin for macOS and Linux |
| `.gitattributes` | Keeps `*.sh` on LF so Bash runs them from a Windows checkout |
| `.claude/agents/` | Claude gates |
| `.claude/commands/` | `/deliver` and `/devin` |
| `.claude/settings.json` | Claude RTK hook |
| `.github/copilot-instructions.md` | Copilot pointer at the contract |
| `.github/instructions/` | Path-scoped Copilot instructions |
| `.github/agents/` | The same gates for Copilot |
| `.agents/skills/` | Procedures, loaded when the task matches |
| `.agents/plans/` | Slice plans for tier M or L work, one per task, committed before fan-out |
| `.agents/runs/` | Delivery records, one per task, with every gate's verdict |
| `ai/` | Ticket, refactor, diagnostics, self-healing, and learning checklists |
| `memory/` | Rules, context, error patterns, and the fact cache |
| `stacks/` | Templates to copy into a target application |
| `mcp/optional.github.json` | GitHub MCP snippet. Needs a token in the environment |
| `.env.example` | Names `GITHUB_PERSONAL_ACCESS_TOKEN`. Value stays empty |
| `scripts/validate_framework.ps1` | Fails when this framework drifts |
| `scripts/validate_framework.sh` | Same checks on bash |
| `scripts/set_caveman.ps1`, `scripts/set_caveman.sh` | Turn caveman on at a level, off, or print its status |
| `scripts/run_delivery.ps1` | Prints the ordered gates, and the waves when `-Plan` is set |
| `scripts/run_delivery.sh` | Same plan on bash |
| `scripts/setup_rtk.ps1` | Checks RTK and optionally runs `rtk init` |
| `scripts/setup_rtk.sh` | Same on bash |
| `scripts/check_slices.ps1` | Checks a slice plan, prints waves, checks a slice branch, names a file's owner |
| `scripts/check_slices.sh` | Same checks on bash |
| `scripts/check_delivery.ps1`, `scripts/check_delivery.sh` | Pass only when a delivery record shows all seven gates passed in order |
| `scripts/sync_hosts.ps1`, `scripts/sync_hosts.sh` | Generate `.grok/skills/` and `.gemini/agents/`; `-Check` fails on drift |
| `scripts/setup_hooks.ps1`, `scripts/setup_hooks.sh` | Point `core.hooksPath` at `.githooks` |

## What validation checks

`powershell -File scripts/validate_framework.ps1` is the test command for this repository. `bash scripts/validate_framework.sh` runs the same checks on bash. It checks that:

- The contract, adapters, skills, agents, playbooks, memory files, stack templates, and scripts exist.
- Each of Rust, Python, and Go has its skill with its key rules, a template, a Cursor rule, a Copilot instruction, and an engineer agent that point at the skill, and `check_slices` accepts its engineer.
- Each skill's front matter `name` matches its directory and a `description` is set.
- `AGENTS.md` names Kotlin, Java, React, and `ai_autonomous_development`, stays within 160 lines, and does not require a model runner.
- MCP files pin Context7 `4.1.1` and Playwright `0.0.82`, contain no `@latest`, and contain no token-shaped strings.
- Removed files stay deleted, including `GEMINI.md`, `scripts/run_parallel_agents.sh`, and stack `AGENTS.md` files under `stacks/`.
- `scripts/run_delivery.sh` prints gates and does not launch a model.
- `memory/cache.md` stays within 40 lines.
- `check_slices` accepts `PLAN_TEMPLATE.md` with `contract` alone in wave 1, names a file's owner, and rejects a plan with overlapping `Owns`.
- The Cursor RTK hook passes a command through, or returns one rewritten command. It does not wrap a command that already starts with `rtk`.
- `ub-mode` holds its three phases, the skip phrase, and the commit rule. `CLAUDE.md` and a Cursor rule route to it.
- `caveman` names its levels and flag file, the flag files stay gitignored, `set_caveman` writes and removes both files, and the compactor tests pass.
- `architecture-patterns`, `design-patterns`, `clean-code`, `twelve-factor`, and `cybersecurity` exist with their reference files, and the architecture-review and stack skills link them.
- The security-engineer agent, wherever present (Claude or Copilot), names the `cybersecurity` skill.
- `rigorous-review` names `MARKET_PATTERNS.md` and the OWASP:2025 line. `*.sh` files stay on LF.
- The delivery plan ends with the final security review. `check_delivery` rejects the unfilled template and a failed gate, and accepts a complete record. The reviewer agents run `review-analysis`, and `cybersecurity` owns the final security review.
- `.grok/skills/` and `.gemini/agents/` match what `sync_hosts` would generate.
- The Gemini RTK hook is registered and passes commands through when `rtk` is missing. The pre-commit hook syncs adapters and runs the PowerShell validator, and CI runs it too.

A passing run prints `Framework validation passed.`

## Project name

The name inside the repository is `ai_autonomous_development`. The folder on disk can remain `kotlin_ai_autonomous` while this workspace is open. Rename that directory after closing it if the path should match.

## License

No license file yet.
