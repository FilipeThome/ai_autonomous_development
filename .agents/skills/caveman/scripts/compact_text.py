"""Deterministic prose compaction (stdlib only). Skips ```fenced``` blocks."""

from __future__ import annotations

import argparse
import re
import sys

_FENCED = re.compile(r"```[\s\S]*?```", re.MULTILINE)

_LITE: list[tuple[str, str]] = [
    (r"\bI hope this helps\.?\s*", ""),
    (r"\bLet me know if you (have any )?questions\.?\s*", ""),
    (r"\bThank you for your (time|patience)\.?\s*", ""),
    (r"\bThanks in advance\.?\s*", ""),
]

_FULL: list[tuple[str, str]] = [
    (r"\bplease note that\s*", ""),
    (r"\bit is important to note that\s*", ""),
    (r"\bin order to\b", "to"),
    (r"\bas a matter of fact,?\s*", ""),
    (r"\bbasically,?\s*", ""),
    (r"\bactually,?\s*", ""),
    (r"\bessentially,?\s*", ""),
    (r"\bkind of\s+", ""),
    (r"\bsort of\s+", ""),
    (r"\breally\s+", ""),
    (r"\bvery\s+", ""),
    (r"\bquite\s+", ""),
    (r"\brather\s+", ""),
]

_ULTRA: list[tuple[str, str]] = [
    (r"\bconfiguration\b", "config"),
    (r"\bconfigurations\b", "configs"),
    (r"\bapplication\b", "app"),
    (r"\bapplications\b", "apps"),
    (r"\benvironment\b", "env"),
    (r"\benvironments\b", "envs"),
    (r"\binformation\b", "info"),
    (r"\bimplementation\b", "impl"),
    (r"\bimplementations\b", "impls"),
    (r"\bapproximately\b", "~"),
]


def _collapse_ws(text: str) -> str:
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def _apply(text: str, pairs: list[tuple[str, str]]) -> str:
    for pattern, repl in pairs:
        text = re.sub(pattern, repl, text, flags=re.IGNORECASE)
    return text


def compact_segment(text: str, level: str) -> str:
    level = level.lower().strip()
    text = _collapse_ws(text)
    if level == "lite":
        text = _apply(text, _LITE)
    elif level == "full":
        text = _apply(text, _LITE)
        text = _apply(text, _FULL)
    elif level == "ultra":
        text = _apply(text, _LITE)
        text = _apply(text, _FULL)
        text = _apply(text, _ULTRA)
    else:
        raise ValueError("level must be lite, full, or ultra")
    return _collapse_ws(text)


def compact_text(text: str, level: str = "full") -> str:
    """Compact prose; leave triple-backtick regions unchanged."""
    out: list[str] = []
    pos = 0
    for match in _FENCED.finditer(text):
        out.append(compact_segment(text[pos : match.start()], level))
        out.append(match.group(0))
        pos = match.end()
    out.append(compact_segment(text[pos:], level))
    return "".join(out)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Compact filler in plain text; fenced ``` blocks are preserved.",
    )
    parser.add_argument(
        "path",
        nargs="?",
        help="UTF-8 file to read; if omitted, read stdin",
    )
    parser.add_argument(
        "--level",
        choices=("lite", "full", "ultra"),
        default="full",
        help="lite: trim closings | full: + hedges | ultra: + common long words",
    )
    args = parser.parse_args()
    if args.path:
        raw = open(args.path, encoding="utf-8").read()
    else:
        raw = sys.stdin.read()
    sys.stdout.write(compact_text(raw, args.level))


if __name__ == "__main__":
    main()
