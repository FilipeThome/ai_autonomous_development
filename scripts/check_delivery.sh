#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: scripts/check_delivery.sh -Record .agents/runs/<task-id>.md" >&2
  exit 2
}

record=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -Record|--record) record="${2:-}"; shift 2 ;;
    *) usage ;;
  esac
done
[[ -n "$record" && -f "$record" ]] || usage

tr -d '\r' <"$record" | awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  BEGIN {
    n = split("architect implement test security review-analysis rigorous-review security-review", order, " ")
    allow["architect"] = "^(approved|skipped: .+)$"
    allow["implement"] = "^done$"
    allow["test"] = "^passed$"
    allow["security"] = "^(secure|skipped: .+)$"
    allow["review-analysis"] = "^accepted$"
    allow["rigorous-review"] = "^accept$"
    allow["security-review"] = "^(no issues|no critical or high)$"
  }
  /^## / { section = substr($0, 4); next }
  section == "Request" && trim($0) != "" && $0 !~ /^<.*>$/ { request = 1 }
  section == "Acceptance" && $0 ~ /^- / && $0 !~ /^- </ { acceptance++ }
  section == "Gates" && $0 ~ /^\|/ {
    split($0, cell, "|")
    gate = trim(cell[2]); verdict = trim(cell[3])
    if (gate == "Gate" || gate ~ /^-+$/) next
    seen++
    if (seen > n || gate != order[seen]) { printf "Gate %d must be %s, found %s\n", seen, order[seen], gate; bad = 1; next }
    if (verdict !~ allow[gate]) { printf "%s has verdict \"%s\"; expected %s\n", gate, verdict, allow[gate]; bad = 1 }
  }
  END {
    if (!request) { print "Request is empty"; bad = 1 }
    if (!acceptance) { print "Acceptance has no criterion"; bad = 1 }
    if (seen != n) { printf "Gates table has %d of %d gates\n", seen, n; bad = 1 }
    if (bad) exit 1
    print "Delivery complete: every gate passed in order."
  }' >&2 && exit 0
exit 1
