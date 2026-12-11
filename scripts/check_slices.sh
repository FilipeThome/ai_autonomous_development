#!/usr/bin/env bash
set -euo pipefail
set -f

usage() {
  cat >&2 <<'TXT'
Usage:
  scripts/check_slices.sh -Plan <plan.md>                                validate ownership and dependencies
  scripts/check_slices.sh -Plan <plan.md> -Waves                         print waves and worktree commands
  scripts/check_slices.sh -Plan <plan.md> -Slice <name> -Base <ref>      fail when the slice branch wrote outside Owns
  scripts/check_slices.sh -Plan <plan.md> -Owner <path>                  print the slice that owns a path
TXT
  exit 2
}

PLAN="" SLICE="" BASE_REF="" OWNER="" WAVES=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -Plan|--plan) PLAN="${2:-}"; shift 2 ;;
    -Slice|--slice) SLICE="${2:-}"; shift 2 ;;
    -Base|--base) BASE_REF="${2:-}"; shift 2 ;;
    -Owner|--owner) OWNER="${2:-}"; shift 2 ;;
    -Waves|--waves) WAVES=1; shift ;;
    *) usage ;;
  esac
done
[[ -n "$PLAN" && -f "$PLAN" ]] || usage

trim() { local v="$1"; v="${v#"${v%%[![:space:]]*}"}"; printf '%s' "${v%"${v##*[![:space:]]}"}"; }

TASK="" BASE="" TIER=""
declare -a NAMES=()
declare -A AGENT=() OWNS=() DEPS=()
current=""
while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%$'\r'}"
  case "$line" in
    "# Plan:"*) TASK="$(trim "${line#\# Plan:}")" ;;
    "Base:"*) [[ -z "$current" ]] && BASE="$(trim "${line#Base:}")" ;;
    "Tier:"*) [[ -z "$current" ]] && TIER="$(trim "${line#Tier:}")" ;;
    "## Slice:"*)
      current="$(trim "${line#\#\# Slice:}")"
      [[ -n "${AGENT[$current]+x}" ]] && { echo "Duplicate slice: $current" >&2; exit 1; }
      NAMES+=("$current"); AGENT[$current]=""; OWNS[$current]=""; DEPS[$current]="" ;;
    "Agent:"*) [[ -n "$current" ]] && AGENT[$current]="$(trim "${line#Agent:}")" ;;
    "Owns:"*) [[ -n "$current" ]] && OWNS[$current]="$(trim "${line#Owns:}")" ;;
    "Depends:"*) [[ -n "$current" ]] && DEPS[$current]="$(trim "${line#Depends:}")" ;;
  esac
done < "$PLAN"

split_list() {
  local raw="$1" item
  [[ "$raw" == "-" ]] && return 0
  IFS=',' read -ra parts <<< "$raw"
  for item in "${parts[@]}"; do
    item="$(trim "$item")"
    [[ -n "$item" ]] && printf '%s\n' "$item"
  done
  return 0
}

owns_path() {
  local slice="$1" path="$2" glob
  while IFS= read -r glob; do
    [[ "$path" == $glob ]] && return 0
  done < <(split_list "${OWNS[$slice]}")
  return 1
}

fixed_prefix() { printf '%s' "${1%%[\*\?\[]*}"; }
has_wildcard() { [[ "$1" == *[\*\?\[]* ]]; }

globs_overlap() {
  local a="$1" b="$2" pa pb
  if ! has_wildcard "$a" && ! has_wildcard "$b"; then [[ "$a" == "$b" ]]; return; fi
  if ! has_wildcard "$a"; then [[ "$a" == $b ]]; return; fi
  if ! has_wildcard "$b"; then [[ "$b" == $a ]]; return; fi
  pa="$(fixed_prefix "$a")"; pb="$(fixed_prefix "$b")"
  [[ "$pa" == "$pb"* || "$pb" == "$pa"* ]]
}

errors=()
[[ -n "$TASK" ]] || errors+=("Missing '# Plan: <task-id>'")
[[ -n "$BASE" ]] || errors+=("Missing 'Base: <integration-branch>'")
case "$TIER" in
  S) CAP=1 ;; M) CAP=3 ;; L) CAP=5 ;;
  *) CAP=0; errors+=("Tier must be S, M, or L") ;;
esac
(( ${#NAMES[@]} > 0 )) || errors+=("No slices")
(( CAP == 0 || ${#NAMES[@]} <= CAP )) || errors+=("Tier $TIER allows $CAP slices, plan has ${#NAMES[@]}")

for s in "${NAMES[@]}"; do
  case "${AGENT[$s]}" in
    kotlin-engineer|java-engineer|react-engineer|rust-engineer|python-engineer|go-engineer|diagnostics) ;;
    *) errors+=("Slice $s: Agent must be kotlin-engineer, java-engineer, react-engineer, rust-engineer, python-engineer, go-engineer, or diagnostics") ;;
  esac
  [[ -n "${OWNS[$s]}" ]] || errors+=("Slice $s: Owns is empty")
  [[ -n "${DEPS[$s]}" ]] || errors+=("Slice $s: Depends is missing (use -)")
  while IFS= read -r d; do
    [[ -n "${AGENT[$d]+x}" ]] || errors+=("Slice $s depends on unknown slice $d")
  done < <(split_list "${DEPS[$s]}")
done

for ((i = 0; i < ${#NAMES[@]}; i++)); do
  for ((j = i + 1; j < ${#NAMES[@]}; j++)); do
    a="${NAMES[$i]}"; b="${NAMES[$j]}"
    while IFS= read -r ga; do
      while IFS= read -r gb; do
        globs_overlap "$ga" "$gb" && errors+=("Slices $a and $b overlap: '$ga' and '$gb'")
      done < <(split_list "${OWNS[$b]}")
    done < <(split_list "${OWNS[$a]}")
  done
done

declare -A WAVE=()
declare -a WAVE_LINES=()
if (( ${#errors[@]} == 0 )); then
  placed=0 wave=0
  while (( placed < ${#NAMES[@]} )); do
    wave=$((wave + 1)); members=()
    for s in "${NAMES[@]}"; do
      [[ -n "${WAVE[$s]+x}" ]] && continue
      ready=1
      while IFS= read -r d; do
        if [[ -z "${WAVE[$d]+x}" ]] || (( WAVE[$d] >= wave )); then ready=0; fi
      done < <(split_list "${DEPS[$s]}")
      (( ready )) && members+=("$s")
    done
    if (( ${#members[@]} == 0 )); then errors+=("Dependency cycle among unplaced slices"); break; fi
    for s in "${members[@]}"; do WAVE[$s]=$wave; placed=$((placed + 1)); done
    WAVE_LINES+=("${members[*]}")
  done
  if [[ -n "${AGENT[contract]+x}" ]] && (( ${#errors[@]} == 0 )); then
    [[ "${WAVE_LINES[0]}" == "contract" ]] || errors+=("Slice contract must run alone in wave 1")
  fi
fi

if (( ${#errors[@]} > 0 )); then
  printf 'Plan rejected: %s\n' "$PLAN" >&2
  printf ' - %s\n' "${errors[@]}" >&2
  exit 1
fi

if [[ -n "$OWNER" ]]; then
  OWNER="${OWNER//\\//}"
  for s in "${NAMES[@]}"; do owns_path "$s" "$OWNER" && { echo "$s"; exit 0; }; done
  echo "none"; exit 0
fi

if [[ -n "$SLICE" ]]; then
  [[ -n "${AGENT[$SLICE]+x}" ]] || { echo "Unknown slice: $SLICE" >&2; exit 1; }
  ref="${BASE_REF:-$BASE}"
  outside=()
  while IFS= read -r f; do
    [[ -z "$f" || "$f" == .agents/plans/* ]] && continue
    owns_path "$SLICE" "$f" || outside+=("$f")
  done < <(git diff --name-only --no-renames "$ref"...HEAD)
  if (( ${#outside[@]} > 0 )); then
    echo "Slice $SLICE wrote outside Owns:" >&2
    printf ' - %s\n' "${outside[@]}" >&2
    exit 1
  fi
  echo "Slice $SLICE stays inside Owns."
  exit 0
fi

echo "Plan accepted: $TASK, tier $TIER, ${#NAMES[@]} slice(s), base $BASE"
if (( WAVES )); then
  repo="$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")"
  n=0
  for line in "${WAVE_LINES[@]}"; do
    n=$((n + 1))
    echo "Wave $n: ${line// /, }"
    for s in $line; do
      echo "  git worktree add ../$repo-$TASK-$s -b agent/$TASK/$s $BASE    # ${AGENT[$s]}"
    done
  done
  echo "Create a wave's worktrees only after the previous wave is merged into $BASE."
fi
