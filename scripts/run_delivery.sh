#!/usr/bin/env bash
set -euo pipefail

TASK=""
LOG_FILE=""
PLAN=""
RECORD=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -Task|--task)
      TASK="${2:-}"
      shift 2
      ;;
    -LogFile|--log-file)
      LOG_FILE="${2:-}"
      shift 2
      ;;
    -Plan|--plan)
      PLAN="${2:-}"
      shift 2
      ;;
    -Record|--record)
      RECORD="${2:-}"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      echo "Usage: scripts/run_delivery.sh -Task \"task description\" [-LogFile path] [-Plan plan.md] [-Record .agents/runs/<task-id>.md]" >&2
      exit 2
      ;;
  esac
done

if [[ -z "$TASK" ]]; then
  echo "Usage: scripts/run_delivery.sh -Task \"task description\" [-LogFile path] [-Plan plan.md] [-Record .agents/runs/<task-id>.md]" >&2
  exit 2
fi

echo "Delivery plan for: $TASK"
echo "Gates are sequential. Start the next gate only after the current one passes. Only implementers of one wave run in parallel."
echo "This script prints the gates. It does not launch a model."

if [[ -n "$LOG_FILE" ]]; then
  echo "0. diagnostics - analyze $LOG_FILE before editing"
fi

echo "0b. record - copy .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md to .agents/runs/<task-id>.md; write the request and acceptance criteria"
echo "1. architect - analyze requirements, choose style and patterns (.agents/skills/architecture-patterns), approve boundaries; threat model when security-relevant"
echo "1b. size - tier S has one implementer; tier M or L needs a slice plan (.agents/skills/parallel-delivery/SKILL.md)"
echo "2. implement - kotlin-engineer, java-engineer, react-engineer, rust-engineer, python-engineer, or go-engineer. Keep existing Kotlin; no stack is ported to another."
if [[ -n "$PLAN" ]]; then
  bash "$(dirname "$0")/check_slices.sh" -Plan "$PLAN" -Waves
  echo "2b. integrate - integrator checks each slice with check_slices -Slice, then merges wave by wave"
fi
echo "3. test - run the stack test command and return failures to the implementer that owns the failing file"
echo "4. security - security-engineer hunts vulnerabilities when a trust boundary changed (.agents/skills/cybersecurity/SKILL.md)"
echo "5. review-analysis - reviewer checks code against the request, the decision, and itself (.agents/skills/review-analysis/SKILL.md)"
echo "6. rigorous-review - reviewer runs the code-review and security-review stages (.agents/skills/rigorous-review/SKILL.md)"
echo "7. security-review - final security review of the branch diff (.agents/skills/security-review/SKILL.md)"
echo "On any failure: fix in the owning slice, then rerun gates 3 to 7. Stop after three failed loops of one gate."
echo "Done: every row of .agents/runs/<task-id>.md passes check_delivery, and memory is updated when a new pattern appeared."
if [[ -n "$RECORD" ]]; then
  bash "$(dirname "$0")/check_delivery.sh" -Record "$RECORD"
fi
