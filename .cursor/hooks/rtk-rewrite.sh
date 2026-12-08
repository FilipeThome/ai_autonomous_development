#!/usr/bin/env bash
set -u

if ! command -v rtk >/dev/null 2>&1; then
  cat >/dev/null || true
  printf '{}\n'
  exit 0
fi

exec rtk hook cursor
