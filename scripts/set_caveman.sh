#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/set_caveman.sh lite|full|ultra|off|status" >&2
  exit 2
}

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
flag="$root/.agents/caveman.local.md"
rule="$root/.cursor/rules/caveman.local.mdc"
level="${1:-}"
[[ $# -le 1 ]] || usage
level="${level#-Level=}"
level="$(printf '%s' "$level" | tr '[:upper:]' '[:lower:]')"

case "$level" in
  status|"")
    if [[ -f "$flag" ]]; then
      sed -n 's/^level: *//p' "$flag" | head -n 1
    else
      echo off
    fi
    ;;
  off)
    rm -f "$flag" "$rule"
    echo "caveman: off"
    ;;
  lite|full|ultra)
    mkdir -p "$(dirname "$flag")" "$(dirname "$rule")"
    cat >"$flag" <<TXT
# Caveman

level: $level

Caveman is on for this clone. Follow \`.agents/skills/caveman/SKILL.md\` at this level for reply prose. Turn it off with \`scripts/set_caveman.sh off\` or \`scripts/set_caveman.ps1 -Level off\`.
TXT
    cat >"$rule" <<TXT
---
description: Caveman reply style is on for this clone
alwaysApply: true
---

# Caveman

Level: $level. Follow \`.agents/skills/caveman/SKILL.md\` for reply prose. The user can switch the level or say "normal mode" per message.
TXT
    echo "caveman: $level (start a new chat)"
    ;;
  *) usage ;;
esac
