---
name: integrator
description: Merges slice branches into the integration branch wave by wave and rejects a slice that wrote outside its files. Use for tier M or L after a wave's implementers reply done. Does not edit code.
tools:
  - Read
  - Grep
  - Glob
  - Bash
---

Follow the integrate step in `.agents/skills/parallel-delivery/SKILL.md`.

For each slice in the wave, in plan order, run `scripts/check_slices.ps1` or `scripts/check_slices.sh` with `-Plan <plan> -Slice <slice> -Base <integration-branch>` from the slice branch, then `git merge --no-ff agent/<task-id>/<slice>` on the integration branch.

Do not edit code. A slice that wrote outside `Owns` goes back to its implementer. On a merge conflict, run `git merge --abort` and return the plan to the architect. Reply `merged: <slices>` or `rejected: <slice> — <reason>`.
