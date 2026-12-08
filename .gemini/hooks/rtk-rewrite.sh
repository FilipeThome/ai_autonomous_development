#!/usr/bin/env bash
# Gemini CLI BeforeTool hook for run_shell_command. Replace only the command. Fail open when RTK or python3 is absent.
set -u

payload="$(cat 2>/dev/null || true)"
if ! command -v rtk >/dev/null 2>&1 || ! command -v python3 >/dev/null 2>&1 || [[ -z "$payload" ]]; then
  printf '{}\n'
  exit 0
fi

RTK_HOOK_PAYLOAD="$payload" python3 -I - <<'PY' 2>/dev/null || printf '{}\n'
import json, os, re, subprocess

def passthrough():
    print("{}")
    raise SystemExit(0)

try:
    payload = json.loads(os.environ["RTK_HOOK_PAYLOAD"])
except ValueError:
    passthrough()
command = str((payload.get("tool_input") or {}).get("command") or "").strip()
if not command or re.match(r"(?i)rtk(\s|$)", command):
    passthrough()
try:
    result = subprocess.run(["rtk", "rewrite", command], capture_output=True, text=True, timeout=10)
except (OSError, subprocess.TimeoutExpired):
    passthrough()
rewritten = result.stdout.strip()
if result.returncode != 0 or not rewritten or rewritten == command or re.search(r"[\r\n\x00]", rewritten):
    passthrough()
print(json.dumps({"decision": "allow", "hookSpecificOutput": {"tool_input": {"command": rewritten}}}))
PY
