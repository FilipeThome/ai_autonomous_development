"""Print character-count savings for bundled samples (reproducible; stdlib only)."""

from __future__ import annotations

import sys

from compact_text import compact_text

# Fixed prose outside code fences — filler-heavy so savings show clearly.
SAMPLES: list[str] = [
    (
        "I hope this helps. Basically, in order to deploy safely, you should "
        "please note that it is important to note that you need to run the test suite first, "
        "because it really is very helpful for catching regressions early in the process. "
        "Let me know if you have any questions."
    ),
    (
        "Actually, the application configuration in this environment is quite complex. "
        "Essentially, you will need to update the implementation details before you proceed."
    ),
    (
        "Thank you for your time. As a matter of fact, sort of unexpectedly, "
        "the pipeline failed rather quickly. Kind of annoying, really."
    ),
]


def _pct(before: int, after: int) -> float:
    if before <= 0:
        return 0.0
    return round(100.0 * (before - after) / before, 1)


def main() -> None:
    print("caveman savings_report (character counts, prose outside ``` fences)\n")
    for level in ("lite", "full", "ultra"):
        before_total = 0
        after_total = 0
        for text in SAMPLES:
            b = len(text)
            a = len(compact_text(text, level))
            before_total += b
            after_total += a
        pct = _pct(before_total, after_total)
        print(f"  level={level:5}  chars {before_total} -> {after_total}  ({pct}% fewer)")
    print("\nRe-run after changing samples: python3 .agents/skills/caveman/scripts/savings_report.py")


if __name__ == "__main__":
    main()
    sys.exit(0)
