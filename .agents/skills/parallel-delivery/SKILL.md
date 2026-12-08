---
name: parallel-delivery
description: Sizes a change by complexity, splits it into slices with disjoint file ownership, and runs several implementers in parallel without colliding. Use when work touches more than one boundary or stack, when an implementer returns split or blocked, or when merging slice branches.
disable-model-invocation: true
---

# Parallel delivery

Parallelism happens inside the implement gate only. Architecture runs before it. Tests and review run once, after the slices are merged. Every file has exactly one writer at a time.

## 1. Size the work

Count what the change touches, then pick the tier. The highest matching row wins.

| Tier | Signals | Implementers | Plan |
| --- | --- | --- | --- |
| S | One boundary, one stack | 1 | None. Use the normal gates. |
| M | Two or three independent boundaries, or two stacks | 2 to 3 | Required |
| L | Four or more boundaries, or a new public contract shared by several boundaries | 3 to 5 | Required, with a `contract` slice |

Never create more slices than independent boundaries. Never split one file across slices. Five implementers is the ceiling. When two slices would edit the same file, merge them into one slice or move that file to the `contract` slice.

## 2. Write the plan

The architect writes `.agents/plans/<task-id>.md` in the shape of [PLAN_TEMPLATE.md](PLAN_TEMPLATE.md) and commits it on the integration branch before any worktree exists. In `Owns`, list globs separated by commas. `*` and `**` both match across directories. Two globs whose fixed prefixes nest, such as `web/src/**` and `web/src/order/**`, count as overlapping, so give slices distinct directories.

Then run:

```text
powershell -File scripts/check_slices.ps1 -Plan .agents/plans/<task-id>.md
scripts/check_slices.sh -Plan .agents/plans/<task-id>.md
```

Do not fan out on a red check. The check fails when a tracked file matches two slices, a dependency is unknown or cyclic, or the slice count exceeds the tier.

## 3. Hot files

These files collide in almost every parallel change. One slice owns each of them, usually `contract`:

- Build files: `build.gradle.kts`, `settings.gradle.kts`, `pom.xml`, `gradle/libs.versions.toml`, `package.json`, and lockfiles
- Configuration: `application.yml`, `application.properties`, `.env.example`
- Migrations: the whole Flyway or Liquibase directory, because version numbers collide
- Registries: route tables, DI modules, barrel `index.ts` files, OpenAPI specs
- Shared DTOs, ports, and interfaces that more than one slice calls

The `contract` slice runs alone in the first wave and merges before any other slice starts. Later slices read its types. They do not change them.

## 4. Fan out

Slices run in waves. A wave holds every slice whose dependencies are merged. `-Waves` prints the order and the worktree commands.

Each implementer gets its own worktree and branch, `agent/<task-id>/<slice>`, created from the integration branch after the previous wave merged. In Claude Code, start each implementer with worktree isolation. Elsewhere use `git worktree add`.

Give each implementer the plan path, its slice name, and nothing else to own. It edits only files that match its `Owns`. It may read anything.

## 5. Implementer replies

An implementer ends with exactly one of these:

```text
done: <slice> — tests run: <command> — result: green
split: <slice> -> <sub-slice>: <globs>; <sub-slice>: <globs> — reason: <why>
blocked: <slice> — needs: <path> — owner: <slice | none> — reason: <why>
```

- `split` when the slice turns out larger than one implementer should carry: more than one module inside it, or work that is clearly independent. Sub-slice globs must be disjoint subsets of the parent `Owns`. One level only, and the total stays within the tier ceiling. At the ceiling, the slice keeps going alone.
- `blocked` when the change needs a file outside `Owns`. Do not edit it. When no slice owns the path, the orchestrator adds it to the requesting slice, re-runs the check, and resumes it. When another slice owns it, the orchestrator adds a follow-up slice that depends on the owner and runs in the next wave.

The orchestrator updates the plan, commits it, and re-runs `check_slices` after every `split` or `blocked`.

## 6. Integrate

The integrator merges one wave at a time, in plan order. Before each merge it runs:

```text
scripts/check_slices.sh -Plan <plan> -Slice <slice> -Base <integration-branch>
```

A file outside `Owns` rejects that branch back to its implementer. A merge conflict means the plan was wrong. Abort the merge, return to the architect, and fix the ownership. Never resolve a conflict by editing code.

## 7. Test and review

The test gate runs once on the integrated branch. A failure goes to the slice that owns the failing file. `-Owner <path>` names it. That implementer fixes it in its own worktree, and the integrator merges again. Review starts on a green suite and also rejects a slice that wrote outside its `Owns`.

Remove the worktrees after the reviewer accepts.
