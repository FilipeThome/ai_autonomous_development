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
  .github/instructions/rust.instructions.md .github/instructions/python.instructions.md
  .github/instructions/go.instructions.md
  .cursor/rules/rust.mdc .cursor/rules/python.mdc .cursor/rules/go.mdc
  stacks/rust/AGENTS.template.md stacks/python/AGENTS.template.md stacks/go/AGENTS.template.md
  .claude/agents/rust-engineer.md .claude/agents/python-engineer.md .claude/agents/go-engineer.md
  .github/agents/rust-engineer.agent.md .github/agents/python-engineer.agent.md
  .github/agents/go-engineer.agent.md
  .cursor/rules/orchestrator.mdc .cursor/rules/kotlin-spring.mdc
  .cursor/rules/java.mdc .cursor/rules/react.mdc
  .cursor/rules/rigorous-review.mdc .cursor/rules/ub-mode.mdc .cursor/rules/security.mdc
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
  scripts/sync_hosts.ps1 scripts/sync_hosts.sh scripts/setup_hooks.ps1 scripts/setup_hooks.sh
  scripts/check_delivery.sh scripts/check_delivery.ps1 .cursor/rules/security-review.mdc
  .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md
  .githooks/pre-commit .gemini/hooks/rtk-rewrite.ps1 .gemini/hooks/rtk-rewrite.sh
  .claude/agents/security-engineer.md .github/agents/security-engineer.agent.md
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
  rust-backend python-backend go-backend
  react-frontend diagnostics-self-heal token-economy rigorous-review
  parallel-delivery ub-mode caveman
  architecture-patterns design-patterns clean-code twelve-factor cybersecurity
  review-analysis security-review engineering-principles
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
for word in Kotlin Java React ai_autonomous_development ub-mode caveman.local.md "## Writing"; do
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

for name in architecture-patterns design-patterns clean-code twelve-factor cybersecurity; do
  grep -q "\.agents/skills/$name/SKILL\.md" .agents/skills/architecture-review/SKILL.md ||
    [[ "$name" == design-patterns ]] || fail "architecture-review must link $name"
  grep -q "\`$name\`" CLAUDE.md || fail "CLAUDE.md must index $name"
done
for skill in kotlin-spring java-spring react-frontend rust-backend python-backend go-backend; do
  for name in ub-mode clean-code design-patterns architecture-patterns cybersecurity; do
    grep -q "\.agents/skills/$name/" ".agents/skills/$skill/SKILL.md" || fail "$skill must link $name"
  done
done
for file in STYLES.md CATALOG.md CQRS.md; do
  [[ -f ".agents/skills/architecture-patterns/$file" ]] || fail "architecture-patterns missing $file"
done
for needle in Layered Hexagonal "Modular monolith" Microservices "Event-driven" "Space-based" Serverless "Cell-based" Microkernel "Requirement signals"; do
  grep -Fq "$needle" .agents/skills/architecture-patterns/STYLES.md || fail "STYLES.md missing $needle"
done
for needle in "Bounded context" Aggregate "Transactional outbox" Saga "Circuit breaker" "Strangler fig" CQRS "Event sourcing"; do
  grep -Fq "$needle" .agents/skills/architecture-patterns/CATALOG.md || fail "CATALOG.md missing $needle"
done
[[ "$(grep -c '^### ' .agents/skills/design-patterns/GOF.md)" -eq 23 ]] || fail "GOF.md must hold the 23 Gang of Four patterns"
[[ -f .agents/skills/design-patterns/BEYOND_GOF.md ]] || fail "design-patterns missing BEYOND_GOF.md"
for needle in SOLID "Dependency rule" "Three laws of TDD"; do
  grep -Fq "$needle" .agents/skills/clean-code/SKILL.md || fail "clean-code missing $needle"
done
[[ "$(grep -cE '^\| (I|II|III|IV|V|VI|VII|VIII|IX|X|XI|XII) \|' .agents/skills/twelve-factor/SKILL.md)" -eq 12 ]] ||
  fail "twelve-factor must list the twelve factors"
for i in 01 02 03 04 05 06 07 08 09 10; do
  grep -q "A$i:2025" .agents/skills/cybersecurity/OWASP_TOP10_2025.md || fail "OWASP_TOP10_2025.md missing A$i:2025"
done
for needle in API1:2023 LLM01:2026 ASI01; do
  grep -Fq "$needle" .agents/skills/cybersecurity/API_AND_AI.md || fail "API_AND_AI.md missing $needle"
done
grep -q "security-engineer" CLAUDE.md || fail "CLAUDE.md must name the security-engineer agent"
grep -q "security engineer" AGENTS.md || fail "AGENTS.md must name the security gate"
for agent in .claude/agents/security-engineer.md .github/agents/security-engineer.agent.md; do
  [[ ! -f "$agent" ]] || grep -q '\.agents/skills/cybersecurity/SKILL\.md' "$agent" ||
    fail "$agent must point at the cybersecurity skill"
done
grep -q '\.agents/skills/cybersecurity/SKILL\.md' .cursor/rules/security.mdc || fail "security rule must point at the skill"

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
waves="$(bash "$check" -Plan "$template" -Waves)"
grep -q "Wave 2: order-service, order-web" <<<"$waves" ||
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
  grep -qxF "$pattern" <(tr -d '\r' < .gitignore) || fail ".gitignore must ignore $pattern"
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

bash scripts/sync_hosts.sh --check || fail "Grok and Gemini adapters drifted; run scripts/sync_hosts.sh"
[[ -f .gemini/agents/security-engineer.md && -f .grok/skills/ub-mode/SKILL.md ]] || fail "host adapters missing"

grep -q "7. security-review" <<<"$plan" || fail "delivery plan must end with the final security review"
for gate in review-analysis rigorous-review security-review; do
  grep -q "| $gate |" .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md || fail "record template missing $gate"
  grep -q "$gate" .agents/skills/autonomous-delivery/SKILL.md || fail "autonomous-delivery missing $gate"
done
! bash scripts/check_delivery.sh -Record .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md >/dev/null 2>&1 ||
  fail "check_delivery must reject the unfilled template"
sed -e "s/^<the user's request, verbatim>$/Cancel a paid order./" \
  -e 's/^- <criterion.*$/- A paid order can be cancelled./' \
  -e 's/| architect | <[^|]*> |/| architect | approved |/' \
  -e 's/| implement | <[^|]*> |/| implement | done |/' \
  -e 's/| test | <[^|]*> |/| test | passed |/' \
  -e 's/| security | <[^|]*> |/| security | secure |/' \
  -e 's/| review-analysis | <[^|]*> |/| review-analysis | accepted |/' \
  -e 's/| rigorous-review | <[^|]*> |/| rigorous-review | accept |/' \
  -e 's/| security-review | <[^|]*> |/| security-review | no issues |/' \
  .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md >"$tmp/record.md"
bash scripts/check_delivery.sh -Record "$tmp/record.md" >/dev/null 2>&1 || fail "check_delivery must accept a complete record"
sed 's/| rigorous-review | accept |/| rigorous-review | reject |/' "$tmp/record.md" >"$tmp/rejected.md"
! bash scripts/check_delivery.sh -Record "$tmp/rejected.md" >/dev/null 2>&1 || fail "check_delivery must reject a failed gate"
grep -q "review-analysis" .claude/agents/reviewer.md || fail ".claude/agents/reviewer.md must run review-analysis"
grep -q "review-analysis" .github/agents/reviewer.agent.md || fail ".github/agents/reviewer.agent.md must run review-analysis"
grep -q "security-review/SKILL.md" .agents/skills/cybersecurity/SKILL.md || fail "cybersecurity must own the final security review"
ep=.agents/skills/engineering-principles
[[ -f "$ep/PRINCIPLES.md" ]] || fail "engineering-principles missing PRINCIPLES.md"
for needle in DES-SRP DES-DRY DES-KISS DES-YAGNI DES-LOD DES-TDA DES-CQS DES-GRASP DES-CUPID ARC-DEP TST-FIRST SEC-LP COL-SMALL "Tensions and resolutions"; do
  grep -Fq "$needle" "$ep/PRINCIPLES.md" || fail "PRINCIPLES.md missing $needle"
done
for skill in architecture-review kotlin-spring java-spring react-frontend rust-backend python-backend go-backend review-analysis rigorous-review cybersecurity autonomous-delivery; do
  grep -q "engineering-principles" ".agents/skills/$skill/SKILL.md" || fail "$skill must link engineering-principles"
done
grep -q "engineering-principles" AGENTS.md || fail "AGENTS.md must name engineering-principles"
grep -q "rtk-rewrite" .gemini/settings.json || fail ".gemini/settings.json must call the RTK rewrite hook"
gemini_out="$(printf '%s' '{"tool_name":"run_shell_command","tool_input":{"command":"git status"}}' |
  env PATH="$tmp/empty" /bin/bash .gemini/hooks/rtk-rewrite.sh 2>/dev/null)"
[[ "$gemini_out" == "{}" ]] || fail "Gemini RTK hook must fail open when rtk is missing"
grep -q "sync_hosts.sh" .githooks/pre-commit || fail "pre-commit must sync the host adapters"
grep -q "validate_framework.ps1" .githooks/pre-commit || fail "pre-commit must run the PowerShell validator"
[[ ! -f .github/workflows/validate.yml ]] || grep -q "validate_framework.ps1" .github/workflows/validate.yml ||
  fail "CI must run the PowerShell validator"

for stack in rust python go; do
  skill=".agents/skills/$stack-backend/SKILL.md"
  for file in ".cursor/rules/$stack.mdc" ".github/instructions/$stack.instructions.md" \
    ".claude/agents/$stack-engineer.md" ".github/agents/$stack-engineer.agent.md"; do
    grep -Fq "$skill" "$file" || fail "$file must point at $skill"
  done
  grep -q "\`$stack-engineer\`" CLAUDE.md || fail "CLAUDE.md must name $stack-engineer"
  grep -Fq "stacks/$stack/AGENTS.template.md" AGENTS.md || fail "AGENTS.md must list the $stack template"
done
for needle in "unwrap" "// SAFETY:" "spawn_blocking" "cargo clippy"; do
  grep -Fq "$needle" .agents/skills/rust-backend/SKILL.md || fail "rust skill missing $needle"
done
for needle in "Type hints" "bare \`except\`" "TaskGroup" "pytest"; do
  grep -Fq "$needle" .agents/skills/python-backend/SKILL.md || fail "python skill missing $needle"
done
for needle in "%w" "errors.Is" "context.Context" "go test -race"; do
  grep -Fq "$needle" .agents/skills/go-backend/SKILL.md || fail "go skill missing $needle"
done
sed 's/Agent: react-engineer/Agent: go-engineer/' "$template" >"$tmp/go-plan.md"
bash "$check" -Plan "$tmp/go-plan.md" >/dev/null 2>&1 || fail "check_slices must accept go-engineer"

echo "Framework validation passed."
