@AGENTS.md

## Skills

Discovered from `.agents/skills/`. This index is name and when, not the procedure.

| Name | When |
| --- | --- |
| `kotlin-spring` | Kotlin, Gradle Kotlin DSL, coroutines, Spring Kotlin |
| `java-spring` | Java, Maven or Gradle, Spring Java |
| `react-frontend` | React, JSX, TSX, hooks |
| `rust-backend` | Rust, Cargo, Tokio, axum, serde |
| `python-backend` | Python, pyproject, FastAPI, Django, asyncio |
| `go-backend` | Go, go.mod, goroutines, net/http, gRPC |
| `architecture-review` | Large work, before code |
| `parallel-delivery` | Tier M or L, a `split` or `blocked` reply, or merging slices |
| `autonomous-delivery` | A ticket, the test gate, or the review gate |
| `diagnostics-self-heal` | A log or a failing command |
| `token-economy` | Shell output, repeated scans, cache, memory, or RTK |
| `rigorous-review` | A code review or a security review, any language |
| `ub-mode` | Every code change: First Make it Work, Then Make it Right, Practice |
| `engineering-principles` | Every gate: SOLID, DRY, KISS, YAGNI, Law of Demeter, GRASP, CUPID, and more, with IDs findings cite |
| `architecture-patterns` | Architecture gate: every style and pattern; the architect decides after the requirements |
| `design-patterns` | Every implement gate: Gang of Four and beyond; the implementer decides |
| `clean-code` | Every code change: SOLID, Clean Architecture, Clean Code |
| `twelve-factor` | Deployable services and frontends, config, logs, startup, jobs |
| `review-analysis` | After the security gate: request vs decision vs code vs tests |
| `security-review` | Last gate of every delivery, or /review-security |
| `cybersecurity` | Threat model, security gate, OWASP Top 10:2025 |
| `caveman` | `.agents/caveman.local.md` exists, or the user asks for brief replies |

## Subagents

Delegate one gate in `.claude/agents/`. Each implementer writes only the files its slice owns. For tier M or L, start one implementer per slice with worktree isolation and run each wave in parallel.

| Gate | Agent |
| --- | --- |
| Architecture, before code on large work | `architect` |
| Kotlin | `kotlin-engineer` |
| Java | `java-engineer` |
| React | `react-engineer` |
| Rust | `rust-engineer` |
| Python | `python-engineer` |
| Go | `go-engineer` |
| Merge slices, tier M or L | `integrator` |
| Tests | `test-engineer` |
| Security: threat model, vulnerability gate after tests, final security review | `security-engineer` |
| Review analysis, then final rigorous review | `reviewer` |
| Incident, before the implementer | `diagnostics` |

MCP servers for this repo are in `.mcp.json`.
