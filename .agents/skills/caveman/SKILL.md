---
name: caveman
description: Short, direct reply prose - drop filler and hedging, keep facts, code, commands, paths, and URLs exact. Off by default. Use when .agents/caveman.local.md exists, or when the user asks for caveman, brief, dense, compact, no fluff, token-efficient, telegraphic, or names a level (lite, full, ultra).
disable-model-invocation: true
---

# Caveman mode

Fewer words in reply prose. Same facts. Tool calls, code, and file contents are unchanged.

## When it is on

- Off by default.
- On for the whole session when `.agents/caveman.local.md` exists. That file names the level. Toggle it with `scripts/set_caveman.ps1 -Level <level>` or `scripts/set_caveman.sh <level>`, where `off` removes it.
- On for one message when the user asks for caveman or brief style, or names a level.
- Off for one message when the user says "verbose" or "normal mode".

## Level

Pick one level and keep it for the whole reply.

| Level | Behavior |
| --- | --- |
| `lite` | No pleasantries or sign-offs. Short sentences. Normal technical wording. |
| `full` | `lite`, plus drop hedges ("basically", "actually", "in order to" -> "to"). Imperative where clear. |
| `ultra` | `full`, plus telegraphic bullets. Omit articles when still readable. Minimal glue words. |

Order: a level the user names in the message, then the level in `.agents/caveman.local.md`, then `full`.

## Examples (full)

- Avoid: "I would generally recommend that you consider running the test suite first, basically because it helps catch regressions early."
- Use: "Run tests first; catches regressions early."
- Avoid: "In order to deploy to production, you will need to merge your pull request and then wait for the pipeline to succeed."
- Use: "Merge PR; wait for green pipeline before prod."

## Hard rules (all levels)

- Never drop or rewrite content inside fenced code blocks or inline code.
- Never alter URLs, file paths, identifiers, numbers, or quoted strings the user must copy.
- Keep real uncertainty. "May break prod" stays, in few words.
- If brevity would hide a safety or compliance risk, state the risk first, then stay short.
- Caveman shapes chat prose only. It does not change gates, reviews, commit messages, or files.

## Output shape

- Answer first. Context only if needed.
- Bullets or paragraphs of one or two lines.
- No sign-off and no filler ("Sure!", "Great question!", "I hope this helps").

## Optional: compact a note

`scripts/compact_text.py` strips common filler outside triple-backtick fences. Python 3.10+, stdlib only, no network.

```bash
python3 .agents/skills/caveman/scripts/compact_text.py ./notes.txt --level full
cat notes.txt | python3 .agents/skills/caveman/scripts/compact_text.py --level ultra
python3 .agents/skills/caveman/scripts/savings_report.py
python3 .agents/skills/caveman/scripts/test_compact_text.py -v
```
