Follow `AGENTS.md` and `.agents/skills/autonomous-delivery/SKILL.md`.

1. Read memory and error patterns.
2. Architecture first when the change crosses modules or adds a dependency.
3. Size the work. Tier S: implement with the Kotlin, Java, or React skill. Tier M or L: follow `.agents/skills/parallel-delivery/SKILL.md`, run one implementer per slice in its own worktree, and merge with the integrator. Keep existing Kotlin.
4. Run the stack tests on the integrated change.
5. Review. Stop if a gate fails.
