#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

fail() {
  echo "$*" >&2
  exit 1
}

required=(
  AGENTS.md CLAUDE.md README.md docs/architecture.md .gitattributes
  .gemini/settings.json .github/copilot-instructions.md
  .github/instructions/kotlin.instructions.md
  .github/instructions/java.instructions.md
  .github/instructions/react.instructions.md
  .cursor/rules/orchestrator.mdc .cursor/rules/kotlin-spring.mdc
  .cursor/rules/java.mdc .cursor/rules/react.mdc
  .cursor/rules/rigorous-review.mdc .cursor/rules/ub-mode.mdc
  .cursor/hooks.json .cursor/hooks/rtk-rewrite.ps1 .cursor/hooks/rtk-rewrite.sh
  .claude/settings.json .claude/hooks/rtk-rewrite.ps1
  .cursor/mcp.json .mcp.json .vscode/mcp.json mcp/optional.github.json .env.example
  memory/memory.md memory/context.md memory/error_patterns.md memory/cache.md
  stacks/kotlin/AGENTS.template.md stacks/java/AGENTS.template.md
  stacks/react/AGENTS.template.md
  scripts/run_delivery.ps1 scripts/run_delivery.sh
  scripts/setup_rtk.ps1 scripts/setup_rtk.sh
  scripts/check_slices.ps1 scripts/check_slices.sh
  scripts/validate_framework.ps1 scripts/validate_framework.sh
  scripts/set_caveman.ps1 scripts/set_caveman.sh
  .agents/skills/parallel-delivery/PLAN_TEMPLATE.md
  .agents/skills/rigorous-review/MARKET_PATTERNS.md
  .agents/skills/ub-mode/README.md .agents/skills/ub-mode/LICENSE
  .agents/skills/caveman/README.md
  .agents/skills/caveman/scripts/compact_text.py
  .agents/skills/caveman/scripts/savings_report.py
  .agents/skills/caveman/scripts/test_compact_text.py
  .idea/ai_autonomous_development.iml .idea/.name
  .claude/agents/architect.md .claude/agents/kotlin-engineer.md
  .claude/agents/java-engineer.md .claude/agents/react-engineer.md
  .claude/agents/test_engineer.md .claude/agents/reviewer.md
  .claude/agents/diagnostics.md .claude/agents/integrator.md
  .claude/commands/deliver.md
  .github/agents/architect.agent.md .github/agents/kotlin-engineer.agent.md
  .github/agents/java-engineer.agent.md .github/agents/react-engineer.agent.md
  .github/agents/test-engineer.agent.md .github/agents/reviewer.agent.md
  .github/agents/diagnostics.agent.md .github/agents/integrator.agent.md
  ai/tickets/ticket_processor.md ai/refactoring/auto_refactor.md
  ai/observability/diagnostics.md ai/observability/self_healing.md
  ai/memory/learning_system.md
)
for path in "${required[@]}"; do
  [[ -f "$path" ]] || fail "Missing $path"
done

skills=(
  autonomous-delivery architecture-review kotlin-spring java-spring
  react-frontend diagnostics-self-heal token-economy rigorous-review
  parallel-delivery ub-mode caveman
)
for name in "${skills[@]}"; do
  path=".agents/skills/$name/SKILL.md"
  [[ -f "$path" ]] || fail "Missing $path"
  grep -Eq "^name:[[:space:]]*$name[[:space:]]*$" "$path" || fail "$path name must be $name"
  grep -Eq "^description:[[:space:]]*[^[:space:]]" "$path" || fail "$path missing description"
done

for path in $( { git ls-files '*.sh' 2>/dev/null || true; ls scripts/*.sh .cursor/hooks/*.sh; ls .claude/hooks/*.sh 2>/dev/null || true; } | sort -u); do
  ! grep -q $'\r' "$path" || fail "$path has CRLF line endings; bash cannot run it"
done
grep -Eq '^\*\.sh[[:space:]]+text[[:space:]]+eol=lf' .gitattributes ||
  fail ".gitattributes must keep *.sh on LF"

[[ "$(wc -l < AGENTS.md | tr -d ' ')" -le 160 ]] || fail "AGENTS.md exceeds 160 lines"
for word in Kotlin Java React ai_autonomous_development ub-mode caveman.local.md; do
  grep -q "$word" AGENTS.md || fail "AGENTS.md missing $word"
done
! grep -q "AI_RUNNER" AGENTS.md || fail "AGENTS.md must not require a model runner"

python3 -I - <<'PY'
import json
import re
from pathlib import Path

for name, key in (
    (".cursor/mcp.json", "mcpServers"),
    (".mcp.json", "mcpServers"),
    (".vscode/mcp.json", "servers"),
):
    raw = Path(name).read_text(encoding="utf-8")
    if re.search(r"ghp_|github_pat_|sk-|AKIA[0-9A-Z]{16}", raw):
        raise SystemExit(f"{name} looks like it contains a secret")
    servers = json.loads(raw)[key]
    for server in ("context7", "playwright"):
        if server not in servers:
            raise SystemExit(f"{name} missing {server}")
    if "@upstash/context7-mcp@4.1.1" not in " ".join(servers["context7"]["args"]):
        raise SystemExit(f"{name} context7 must be pinned to 4.1.1")
    if "@playwright/mcp@0.0.82" not in " ".join(servers["playwright"]["args"]):
        raise SystemExit(f"{name} playwright must be pinned to 0.0.82")
    if "@latest" in raw:
        raise SystemExit(f"{name} must not use @latest")
PY

removed=(
  scripts/run_parallel_agents.sh .claude/agents/backend_engineer.md
  .idea/kotlin_ai_autonomous.iml GEMINI.md
  stacks/kotlin/AGENTS.md stacks/java/AGENTS.md stacks/react/AGENTS.md
)
for path in "${removed[@]}"; do
  [[ ! -e "$path" ]] || fail "$path must stay deleted"
done

for needle in runBlocking GlobalScope MockK '!!' requireNotNull; do
  grep -Fq "$needle" .agents/skills/kotlin-spring/SKILL.md || fail "kotlin skill missing $needle"
done

! grep -q "claude run" scripts/run_delivery.sh || fail "run_delivery.sh must not hardcode claude run"
grep -q "does not launch a model" scripts/run_delivery.sh ||
  fail "run_delivery.sh must say it does not launch a model"
! grep -q "AI_RUNNER" scripts/run_delivery.sh || fail "run_delivery.sh must not require a model runner"
plan="$(bash scripts/run_delivery.sh -Task "validate gates")"
grep -q "Keep existing Kotlin" <<<"$plan" || fail "delivery plan dropped Kotlin"

docs=(
  ai/tickets/ticket_processor.md ai/refactoring/auto_refactor.md
  ai/observability/diagnostics.md ai/observability/self_healing.md
  ai/memory/learning_system.md
)
for path in "${docs[@]}"; do
  [[ "$(wc -l < "$path" | tr -d ' ')" -ge 8 ]] || fail "$path is still a stub"
done
[[ "$(wc -l < memory/cache.md | tr -d ' ')" -le 40 ]] || fail "memory/cache.md exceeds 40 lines"

review_rule=.cursor/rules/rigorous-review.mdc
grep -q '\.agents/skills/rigorous-review/SKILL\.md' "$review_rule" ||
  fail "rigorous-review rule must point at the skill"
! grep -Eq '^alwaysApply:[[:space:]]*true[[:space:]]*$' "$review_rule" ||
  fail "rigorous-review rule must not always apply"
! grep -Eq '^globs:' "$review_rule" || fail "rigorous-review rule must stay task-scoped"
for needle in "Code review" "Security review" "Verdict: accept" \
  "SECURITY_REVIEW.md" "LANGUAGE_HAZARDS.md" "MARKET_PATTERNS.md" "OWASP:2025"; do
  grep -Fq "$needle" .agents/skills/rigorous-review/SKILL.md ||
    fail "rigorous-review skill missing $needle"
done
for file in CODE_REVIEW.md SECURITY_REVIEW.md LANGUAGE_HAZARDS.md; do
  grep -q blocker ".agents/skills/rigorous-review/$file" || fail "rigorous-review $file missing blocker"
done

check="scripts/check_slices.sh"
template=".agents/skills/parallel-delivery/PLAN_TEMPLATE.md"
bash "$check" -Plan "$template" -Waves | grep -q "Wave 2: order-service, order-web" ||
  fail "check_slices must accept PLAN_TEMPLATE.md and run contract alone in wave 1"
[[ "$(bash "$check" -Plan "$template" -Owner order-core/src/main/kotlin/Order.kt)" == "order-service" ]] ||
  fail "check_slices -Owner must name the owning slice"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
sed 's#web/src/features/order/\*\*#order-core/src/web/**#' "$template" >"$tmp/overlap.md"
! bash "$check" -Plan "$tmp/overlap.md" >/dev/null 2>&1 ||
  fail "check_slices must reject slices with overlapping Owns"

for needle in split: blocked: contract worktree check_slices; do
  grep -Fq "$needle" .agents/skills/parallel-delivery/SKILL.md || fail "parallel-delivery skill missing $needle"
done
for needle in rtk memory/cache.md "prompt cache" "4 minutes"; do
  grep -Fiq "$needle" .agents/skills/token-economy/SKILL.md || fail "token-economy skill missing $needle"
done

ub=.agents/skills/ub-mode/SKILL.md
for needle in "First Make it Work" "Then Make it Right" "# Practice" "skip ub-mode" \
  "Commit only when the user asks" "PIT"; do
  grep -Fq "$needle" "$ub" || fail "ub-mode skill missing $needle"
done
grep -q '\.agents/skills/ub-mode/SKILL\.md' .cursor/rules/ub-mode.mdc ||
  fail "ub-mode rule must point at the skill"
grep -q '`ub-mode`' CLAUDE.md || fail "CLAUDE.md must index ub-mode"
grep -q '`caveman`' CLAUDE.md || fail "CLAUDE.md must index caveman"

for needle in caveman.local.md lite full ultra "fenced code"; do
  grep -Fq "$needle" .agents/skills/caveman/SKILL.md || fail "caveman skill missing $needle"
done
for pattern in '*.local.md' '*.local.mdc'; do
  tr -d '\r' < .gitignore | grep -qxF "$pattern" || fail ".gitignore must ignore $pattern"
done
[[ ! -e .agents/caveman.local.md ]] || git check-ignore -q .agents/caveman.local.md ||
  fail ".agents/caveman.local.md must stay untracked"

mkdir -p "$tmp/toggle/scripts"
cp scripts/set_caveman.sh "$tmp/toggle/scripts/"
bash "$tmp/toggle/scripts/set_caveman.sh" ultra >/dev/null
grep -q '^level: ultra$' "$tmp/toggle/.agents/caveman.local.md" || fail "set_caveman must write the level"
grep -q '^alwaysApply: true$' "$tmp/toggle/.cursor/rules/caveman.local.mdc" ||
  fail "set_caveman must write the Cursor rule"
[[ "$(bash "$tmp/toggle/scripts/set_caveman.sh" status)" == "ultra" ]] || fail "set_caveman status must report the level"
bash "$tmp/toggle/scripts/set_caveman.sh" off >/dev/null
[[ ! -e "$tmp/toggle/.agents/caveman.local.md" && ! -e "$tmp/toggle/.cursor/rules/caveman.local.mdc" ]] ||
  fail "set_caveman off must remove both files"
python3 -I .agents/skills/caveman/scripts/test_compact_text.py >/dev/null 2>&1 ||
  fail "caveman compact_text tests failed"

grep -q "rtk-rewrite" .cursor/hooks.json || fail ".cursor/hooks.json must call the RTK rewrite hook"
grep -q "rtk-rewrite" .claude/settings.json || fail ".claude/settings.json must call the RTK rewrite hook"
for hook in .cursor/hooks/rtk-rewrite.sh .claude/hooks/rtk-rewrite.sh; do
  [[ -f "$hook" || "$hook" == .cursor/* ]] || continue
  out="$(printf '%s' '{"tool_name":"Bash","tool_input":{"command":"git status"}}' |
    env PATH="$tmp/empty" /bin/bash "$hook" 2>/dev/null)"
  [[ "$out" == "{}" ]] || fail "$hook must fail open when rtk is missing"
done

echo "Framework validation passed."
