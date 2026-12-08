#!/usr/bin/env bash
set -euo pipefail

apply=false
if [[ "${1:-}" == "--apply" || "${1:-}" == "-Apply" ]]; then
  apply=true
elif [[ $# -gt 0 ]]; then
  echo "Usage: scripts/setup_rtk.sh [--apply]" >&2
  exit 2
fi

if ! command -v rtk >/dev/null 2>&1; then
  echo "rtk is not on PATH."
  echo "Install Rust Token Killer from https://github.com/rtk-ai/rtk."
  echo "Confirm with: rtk gain"
  echo "The project hooks no-op until that command exists."
  $apply && exit 1
  exit 0
fi

echo "rtk: $(command -v rtk)"
rtk --version
if $apply; then
  rtk init --agent cursor
  rtk init
  echo "Official RTK init finished. Restart the coding agent."
else
  echo "Hooks already configured. Pass --apply to run rtk init for this project."
fi
