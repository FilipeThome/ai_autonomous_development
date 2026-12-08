# Caveman skill

Makes the agent answer in short, plain sentences: less small talk, fewer filler words, the same facts. Shorter replies usually mean fewer output tokens and faster reading. The drop depends on the model and the task; it is not a fixed percentage.

## Turn it on or off

The toggle is local to your clone. `.agents/caveman.local.md` and `.cursor/rules/caveman.local.mdc` are gitignored, so a teammate's setting never reaches you.

```powershell
powershell -File scripts/set_caveman.ps1 -Level full    # lite | full | ultra
powershell -File scripts/set_caveman.ps1 -Level off
```

```bash
scripts/set_caveman.sh full    # lite | full | ultra
scripts/set_caveman.sh off
```

Start a new chat after switching. Every host that reads `AGENTS.md` sees the flag file. Cursor also gets an always-apply rule, so the switch holds even before the agent reads the contract.

Per message, without the toggle:

```text
Use caveman, ultra level. What does git rebase do?
Normal mode for this answer: explain the slice plan in detail.
```

## Levels

| Level | What you get |
| --- | --- |
| `lite` | Shorter, mostly normal sentences |
| `full` | Default. Fewer hedges and filler, still clear |
| `ultra` | Very tight bullets with few glue words |

## What stays exact

- Code in fenced blocks and inline code
- URLs, paths, identifiers, numbers, and commands you copy
- Real risk and real uncertainty, said in fewer words

## Optional: shrink a note you wrote

`scripts/compact_text.py` strips filler outside code fences. The result is deterministic.

```bash
python3 .agents/skills/caveman/scripts/compact_text.py ./my-notes.txt --level full
python3 .agents/skills/caveman/scripts/savings_report.py
python3 .agents/skills/caveman/scripts/test_compact_text.py -v
```

On the bundled samples, `lite` removes about 15% of characters, `full` about 42%, and `ultra` about 48%. Trust your own `savings_report.py` output if it differs.
