@AGENTS.md

## Skills

Discovered from `.agents/skills/`. This index is name and when, not the procedure.

| Name | When |
| --- | --- |
| `kotlin-spring` | Kotlin, Gradle Kotlin DSL, coroutines, Spring Kotlin |
| `java-spring` | Java, Maven or Gradle, Spring Java |
| `react-frontend` | React, JSX, TSX, hooks |
| `architecture-review` | Large work, before code |
| `parallel-delivery` | Tier M or L, a `split` or `blocked` reply, or merging slices |
| `autonomous-delivery` | A ticket, the test gate, or the review gate |
| `diagnostics-self-heal` | A log or a failing command |
| `token-economy` | Shell output, repeated scans, cache, memory, or RTK |
| `rigorous-review` | A code review or a security review, any language |
| `ub-mode` | Every code change: First Make it Work, Then Make it Right, Practice |
| `caveman` | `.agents/caveman.local.md` exists, or the user asks for brief replies |

## Subagents

Delegate one gate in `.claude/agents/`. Each implementer writes only the files its slice owns. For tier M or L, start one implementer per slice with worktree isolation and run each wave in parallel.

| Gate | Agent |
| --- | --- |
| Architecture, before code on large work | `architect` |
| Kotlin | `kotlin-engineer` |
| Java | `java-engineer` |
| React | `react-engineer` |
| Merge slices, tier M or L | `integrator` |
| Tests | `test-engineer` |
| Review | `reviewer` |
| Incident, before the implementer | `diagnostics` |

MCP servers for this repo are in `.mcp.json`.
