---
applyTo: "**/*.py"
---

# Python

Follow `stacks/python/AGENTS.template.md` and `.agents/skills/python-backend/SKILL.md`.

- Keep this code in Python. Use the package manager already in the repository.
- Type hints on every signature. Typed data instead of untyped dicts.
- Specific exceptions. No bare `except`. No mutable default arguments.
- No blocking call inside `async def`.
- Test behavior with pytest. Run the linter and type checker the repository configures.
