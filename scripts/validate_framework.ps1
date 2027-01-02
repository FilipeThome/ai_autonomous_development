$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

function Assert-File([string]$RelativePath) {
    $path = Join-Path $root $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing $RelativePath"
    }
}

$required = @(
    "AGENTS.md",
    "CLAUDE.md",
    ".gitattributes",
    "README.md",
    "docs/architecture.md",
    ".gemini/settings.json",
    ".github/copilot-instructions.md",
    ".github/instructions/kotlin.instructions.md",
    ".github/instructions/java.instructions.md",
    ".github/instructions/react.instructions.md",
    ".github/instructions/rust.instructions.md",
    ".github/instructions/python.instructions.md",
    ".github/instructions/go.instructions.md",
    ".cursor/rules/rust.mdc",
    ".cursor/rules/python.mdc",
    ".cursor/rules/go.mdc",
    "stacks/rust/AGENTS.template.md",
    "stacks/python/AGENTS.template.md",
    "stacks/go/AGENTS.template.md",
    ".claude/agents/rust-engineer.md",
    ".claude/agents/python-engineer.md",
    ".claude/agents/go-engineer.md",
    ".github/agents/rust-engineer.agent.md",
    ".github/agents/python-engineer.agent.md",
    ".github/agents/go-engineer.agent.md",
    ".cursor/rules/orchestrator.mdc",
    ".cursor/rules/kotlin-spring.mdc",
    ".cursor/rules/java.mdc",
    ".cursor/rules/react.mdc",
    ".cursor/rules/rigorous-review.mdc",
    ".cursor/rules/ub-mode.mdc",
    ".cursor/rules/security.mdc",
    ".agents/skills/architecture-patterns/STYLES.md",
    ".agents/skills/architecture-patterns/CATALOG.md",
    ".agents/skills/architecture-patterns/CQRS.md",
    ".agents/skills/design-patterns/GOF.md",
    ".agents/skills/design-patterns/BEYOND_GOF.md",
    ".agents/skills/cybersecurity/OWASP_TOP10_2025.md",
    ".agents/skills/cybersecurity/API_AND_AI.md",
    ".cursor/hooks.json",
    ".cursor/hooks/rtk-rewrite.ps1",
    ".cursor/hooks/rtk-rewrite.sh",
    ".claude/hooks/rtk-rewrite.ps1",
    ".cursor/mcp.json",
    ".mcp.json",
    ".vscode/mcp.json",
    "mcp/optional.github.json",
    ".env.example",
    "memory/memory.md",
    "memory/context.md",
    "memory/error_patterns.md",
    "memory/cache.md",
    "stacks/kotlin/AGENTS.template.md",
    "stacks/java/AGENTS.template.md",
    "stacks/react/AGENTS.template.md",
    "scripts/run_delivery.ps1",
    "scripts/run_delivery.sh",
    "scripts/setup_rtk.ps1",
    "scripts/setup_rtk.sh",
    "scripts/validate_framework.sh",
    "scripts/set_caveman.ps1",
    "scripts/set_caveman.sh",
    "scripts/sync_hosts.ps1",
    "scripts/sync_hosts.sh",
    "scripts/setup_hooks.ps1",
    "scripts/setup_hooks.sh",
    ".githooks/pre-commit",
    "scripts/check_delivery.ps1",
    "scripts/check_delivery.sh",
    ".cursor/rules/security-review.mdc",
    ".agents/skills/autonomous-delivery/RECORD_TEMPLATE.md",
    ".gemini/hooks/rtk-rewrite.ps1",
    ".gemini/hooks/rtk-rewrite.sh",
    ".claude/agents/security-engineer.md",
    ".github/agents/security-engineer.agent.md",
    ".gemini/agents/security-engineer.md",
    ".grok/skills/ub-mode/SKILL.md",
    "scripts/check_slices.ps1",
    "scripts/check_slices.sh",
    ".agents/skills/parallel-delivery/PLAN_TEMPLATE.md",
    ".agents/skills/rigorous-review/MARKET_PATTERNS.md",
    ".agents/skills/ub-mode/README.md",
    ".agents/skills/ub-mode/LICENSE",
    ".agents/skills/caveman/README.md",
    ".agents/skills/caveman/scripts/compact_text.py",
    ".agents/skills/caveman/scripts/savings_report.py",
    ".agents/skills/caveman/scripts/test_compact_text.py",
    ".idea/ai_autonomous_development.iml",
    ".idea/.name",
    ".claude/agents/architect.md",
    ".claude/agents/kotlin-engineer.md",
    ".claude/agents/java-engineer.md",
    ".claude/agents/react-engineer.md",
    ".claude/agents/test_engineer.md",
    ".claude/agents/reviewer.md",
    ".claude/agents/diagnostics.md",
    ".claude/agents/integrator.md",
    ".claude/commands/deliver.md",
    ".github/agents/architect.agent.md",
    ".github/agents/kotlin-engineer.agent.md",
    ".github/agents/java-engineer.agent.md",
    ".github/agents/react-engineer.agent.md",
    ".github/agents/test-engineer.agent.md",
    ".github/agents/reviewer.agent.md",
    ".github/agents/diagnostics.agent.md",
    ".github/agents/integrator.agent.md",
    "ai/tickets/ticket_processor.md",
    "ai/refactoring/auto_refactor.md",
    "ai/observability/diagnostics.md",
    "ai/observability/self_healing.md",
    "ai/memory/learning_system.md"
)

foreach ($relativePath in $required) {
    Assert-File $relativePath
}

$skills = @(
    "autonomous-delivery",
    "architecture-review",
    "kotlin-spring",
    "java-spring",
    "react-frontend",
    "rust-backend",
    "python-backend",
    "go-backend",
    "diagnostics-self-heal",
    "token-economy",
    "rigorous-review",
    "parallel-delivery",
    "ub-mode",
    "caveman",
    "architecture-patterns",
    "design-patterns",
    "clean-code",
    "twelve-factor",
    "cybersecurity",
    "review-analysis",
    "security-review",
    "engineering-principles"
)

foreach ($name in $skills) {
    $relativePath = ".agents/skills/$name/SKILL.md"
    Assert-File $relativePath
    $text = Get-Content -LiteralPath (Join-Path $root $relativePath) -Raw
    if ($text -notmatch "(?m)^name:\s*$name\s*$") {
        throw "$relativePath name must be $name"
    }
    if ($text -notmatch "(?m)^description:\s*\S+") {
        throw "$relativePath missing description"
    }
}

$agentLines = Get-Content -LiteralPath (Join-Path $root "AGENTS.md")
if ($agentLines.Count -gt 160) {
    throw "AGENTS.md has $($agentLines.Count) lines (max 160)"
}
$agentText = $agentLines -join "`n"
foreach ($word in @("Kotlin", "Java", "React", "ai_autonomous_development", "ub-mode", "caveman.local.md", "## Writing")) {
    if ($agentText -notmatch $word) {
        throw "AGENTS.md missing $word"
    }
}
if ($agentText -match "AI_RUNNER") {
    throw "AGENTS.md must not require a model runner"
}

function Assert-Mcp([string]$RelativePath, [string]$PropertyName) {
    Assert-File $RelativePath
    $path = Join-Path $root $RelativePath
    $raw = Get-Content -LiteralPath $path -Raw
    if ($raw -match "ghp_|github_pat_|sk-|AKIA[0-9A-Z]{16}") {
        throw "$RelativePath looks like it contains a secret"
    }
    $json = $raw | ConvertFrom-Json
    $servers = $json.$PropertyName
    if (-not $servers.context7) {
        throw "$RelativePath missing context7"
    }
    if (-not $servers.playwright) {
        throw "$RelativePath missing playwright"
    }
    $contextArgs = @($servers.context7.args) -join " "
    $playwrightArgs = @($servers.playwright.args) -join " "
    if ($contextArgs -notmatch "@upstash/context7-mcp@4\.1\.1") {
        throw "$RelativePath context7 must be pinned to 4.1.1"
    }
    if ($playwrightArgs -notmatch "@playwright/mcp@0\.0\.82") {
        throw "$RelativePath playwright must be pinned to 0.0.82"
    }
    if ($raw -match "@latest") {
        throw "$RelativePath must not use @latest"
    }
}

Assert-Mcp ".cursor/mcp.json" "mcpServers"
Assert-Mcp ".mcp.json" "mcpServers"
Assert-Mcp ".vscode/mcp.json" "servers"

$removed = @(
    "scripts/run_parallel_agents.sh",
    ".claude/agents/backend_engineer.md",
    ".idea/kotlin_ai_autonomous.iml",
    "GEMINI.md",
    "stacks/kotlin/AGENTS.md",
    "stacks/java/AGENTS.md",
    "stacks/react/AGENTS.md"
)
foreach ($relativePath in $removed) {
    if (Test-Path -LiteralPath (Join-Path $root $relativePath)) {
        throw "$relativePath must stay deleted"
    }
}

$kotlinSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/kotlin-spring/SKILL.md") -Raw
foreach ($needle in @("runBlocking", "GlobalScope", "MockK", "!!", "requireNotNull")) {
    if ($kotlinSkill -notmatch [regex]::Escape($needle)) {
        throw "kotlin skill missing $needle"
    }
}

$delivery = Get-Content -LiteralPath (Join-Path $root "scripts/run_delivery.sh") -Raw
if ($delivery -match "claude run") {
    throw "run_delivery.sh must not hardcode claude run"
}
if ($delivery -notmatch "does not launch a model") {
    throw "run_delivery.sh must say it does not launch a model"
}
if ($delivery -match "AI_RUNNER") {
    throw "run_delivery.sh must not require a model runner"
}

$plan = & (Join-Path $root "scripts/run_delivery.ps1") -Task "validate gates"
$planText = $plan -join "`n"
if ($planText -notmatch "Keep existing Kotlin") {
    throw "delivery plan dropped Kotlin"
}

foreach ($doc in @(
    "ai/tickets/ticket_processor.md",
    "ai/refactoring/auto_refactor.md",
    "ai/observability/diagnostics.md",
    "ai/observability/self_healing.md",
    "ai/memory/learning_system.md"
)) {
    $count = (Get-Content -LiteralPath (Join-Path $root $doc)).Count
    if ($count -lt 8) {
        throw "$doc is still a stub"
    }
}

$cacheLines = Get-Content -LiteralPath (Join-Path $root "memory/cache.md")
if ($cacheLines.Count -gt 40) {
    throw "memory/cache.md has $($cacheLines.Count) lines (max 40)"
}

$reviewRule = Get-Content -LiteralPath (Join-Path $root ".cursor/rules/rigorous-review.mdc") -Raw
if ($reviewRule -notmatch "\.agents/skills/rigorous-review/SKILL\.md") {
    throw "rigorous-review rule must point at the skill"
}
if ($reviewRule -match "(?m)^alwaysApply:\s*true\s*$") {
    throw "rigorous-review rule must not always apply"
}
if ($reviewRule -match "(?m)^globs:") {
    throw "rigorous-review rule must stay task-scoped, not file-scoped"
}

$reviewSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/rigorous-review/SKILL.md") -Raw
foreach ($needle in @("Code review", "Security review", "Verdict: accept", "SECURITY_REVIEW.md", "LANGUAGE_HAZARDS.md", "MARKET_PATTERNS.md", "OWASP:2025")) {
    if ($reviewSkill -notmatch [regex]::Escape($needle)) {
        throw "rigorous-review skill missing $needle"
    }
}
foreach ($stageFile in @("CODE_REVIEW.md", "SECURITY_REVIEW.md", "LANGUAGE_HAZARDS.md")) {
    $stageText = Get-Content -LiteralPath (Join-Path $root ".agents/skills/rigorous-review/$stageFile") -Raw
    if ($stageText -notmatch "blocker") {
        throw "rigorous-review $stageFile missing blocker"
    }
}

$checkSlices = Join-Path $root "scripts/check_slices.ps1"
$template = Join-Path $root ".agents/skills/parallel-delivery/PLAN_TEMPLATE.md"
$accepted = & $checkSlices -Plan $template -Waves
if ($LASTEXITCODE -ne 0 -or (($accepted -join "`n") -notmatch "Wave 2: order-service, order-web")) {
    throw "check_slices must accept PLAN_TEMPLATE.md and run contract alone in wave 1"
}
$owner = & $checkSlices -Plan $template -Owner "order-core/src/main/kotlin/Order.kt"
if ($owner -ne "order-service") {
    throw "check_slices -Owner must name the owning slice"
}
$overlapPlan = Join-Path ([System.IO.Path]::GetTempPath()) "check_slices_overlap_$PID.md"
try {
    (Get-Content -LiteralPath $template -Raw) -replace "web/src/features/order/\*\*", "order-core/src/web/**" |
        Set-Content -LiteralPath $overlapPlan
    & $checkSlices -Plan $overlapPlan 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        throw "check_slices must reject slices with overlapping Owns"
    }
}
finally {
    Remove-Item -LiteralPath $overlapPlan -ErrorAction SilentlyContinue
}

$parallelSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/parallel-delivery/SKILL.md") -Raw
foreach ($needle in @("split:", "blocked:", "contract", "worktree", "check_slices")) {
    if ($parallelSkill -notmatch [regex]::Escape($needle)) {
        throw "parallel-delivery skill missing $needle"
    }
}

$tokenSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/token-economy/SKILL.md") -Raw
foreach ($needle in @("rtk", "memory/cache.md", "prompt cache", "4 minutes")) {
    if ($tokenSkill -notmatch [regex]::Escape($needle)) {
        throw "token-economy skill missing $needle"
    }
}

function Get-Text([string]$RelativePath) {
    return Get-Content -LiteralPath (Join-Path $root $RelativePath) -Raw
}
$archReview = Get-Text ".agents/skills/architecture-review/SKILL.md"
foreach ($name in @("architecture-patterns", "clean-code", "twelve-factor", "cybersecurity", "ub-mode")) {
    if ($archReview -notmatch [regex]::Escape(".agents/skills/$name/SKILL.md")) {
        throw "architecture-review must link $name"
    }
}
$claudeIndex = Get-Text "CLAUDE.md"
foreach ($name in @("architecture-patterns", "design-patterns", "clean-code", "twelve-factor", "cybersecurity", "security-engineer")) {
    if ($claudeIndex -notmatch [regex]::Escape("``$name``")) {
        throw "CLAUDE.md must index $name"
    }
}
foreach ($skill in @("kotlin-spring", "java-spring", "react-frontend", "rust-backend", "python-backend", "go-backend")) {
    $skillText = Get-Text ".agents/skills/$skill/SKILL.md"
    foreach ($name in @("ub-mode", "clean-code", "design-patterns", "architecture-patterns", "cybersecurity")) {
        if ($skillText -notmatch [regex]::Escape(".agents/skills/$name/")) {
            throw "$skill must link $name"
        }
    }
}
$styles = Get-Text ".agents/skills/architecture-patterns/STYLES.md"
foreach ($needle in @("Layered", "Hexagonal", "Modular monolith", "Microservices", "Event-driven", "Space-based", "Serverless", "Cell-based", "Microkernel", "Requirement signals")) {
    if ($styles -notmatch [regex]::Escape($needle)) { throw "STYLES.md missing $needle" }
}
$catalog = Get-Text ".agents/skills/architecture-patterns/CATALOG.md"
foreach ($needle in @("Bounded context", "Aggregate", "Transactional outbox", "Saga", "Circuit breaker", "Strangler fig", "CQRS", "Event sourcing")) {
    if ($catalog -notmatch [regex]::Escape($needle)) { throw "CATALOG.md missing $needle" }
}
$gofCount = @(Get-Content -LiteralPath (Join-Path $root ".agents/skills/design-patterns/GOF.md") | Where-Object { $_ -match "^### " }).Count
if ($gofCount -ne 23) { throw "GOF.md must hold the 23 Gang of Four patterns (found $gofCount)" }
$cleanCode = Get-Text ".agents/skills/clean-code/SKILL.md"
foreach ($needle in @("SOLID", "Dependency rule", "Three laws of TDD")) {
    if ($cleanCode -notmatch [regex]::Escape($needle)) { throw "clean-code missing $needle" }
}
$factorCount = @(Get-Content -LiteralPath (Join-Path $root ".agents/skills/twelve-factor/SKILL.md") | Where-Object { $_ -match "^\| (I|II|III|IV|V|VI|VII|VIII|IX|X|XI|XII) \|" }).Count
if ($factorCount -ne 12) { throw "twelve-factor must list the twelve factors (found $factorCount)" }
$owasp = Get-Text ".agents/skills/cybersecurity/OWASP_TOP10_2025.md"
foreach ($i in @("01", "02", "03", "04", "05", "06", "07", "08", "09", "10")) {
    if ($owasp -notmatch "A${i}:2025") { throw "OWASP_TOP10_2025.md missing A${i}:2025" }
}
$apiAi = Get-Text ".agents/skills/cybersecurity/API_AND_AI.md"
foreach ($needle in @("API1:2023", "LLM01:2026", "ASI01")) {
    if ($apiAi -notmatch [regex]::Escape($needle)) { throw "API_AND_AI.md missing $needle" }
}
if ((Get-Text "AGENTS.md") -notmatch "security engineer") { throw "AGENTS.md must name the security gate" }
foreach ($agent in @(".claude/agents/security-engineer.md", ".github/agents/security-engineer.agent.md")) {
    if ((Test-Path -LiteralPath (Join-Path $root $agent)) -and ((Get-Text $agent) -notmatch "\.agents/skills/cybersecurity/SKILL\.md")) {
        throw "$agent must point at the cybersecurity skill"
    }
}
if ((Get-Text ".cursor/rules/security.mdc") -notmatch "\.agents/skills/cybersecurity/SKILL\.md") {
    throw "security rule must point at the skill"
}

$ubSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/ub-mode/SKILL.md") -Raw
foreach ($needle in @("First Make it Work", "Then Make it Right", "# Practice", "skip ub-mode", "Commit only when the user asks", "PIT")) {
    if ($ubSkill -notmatch [regex]::Escape($needle)) {
        throw "ub-mode skill missing $needle"
    }
}
$ubRule = Get-Content -LiteralPath (Join-Path $root ".cursor/rules/ub-mode.mdc") -Raw
if ($ubRule -notmatch "\.agents/skills/ub-mode/SKILL\.md") {
    throw "ub-mode rule must point at the skill"
}
$claudeText = Get-Content -LiteralPath (Join-Path $root "CLAUDE.md") -Raw
foreach ($name in @("ub-mode", "caveman")) {
    if ($claudeText -notmatch [regex]::Escape("``$name``")) {
        throw "CLAUDE.md must index $name"
    }
}

$cavemanSkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/caveman/SKILL.md") -Raw
foreach ($needle in @("caveman.local.md", "lite", "full", "ultra", "fenced code")) {
    if ($cavemanSkill -notmatch [regex]::Escape($needle)) {
        throw "caveman skill missing $needle"
    }
}
$ignore = Get-Content -LiteralPath (Join-Path $root ".gitignore")
foreach ($pattern in @("*.local.md", "*.local.mdc")) {
    if ($ignore -notcontains $pattern) {
        throw ".gitignore must ignore $pattern"
    }
}
$attributes = Get-Content -LiteralPath (Join-Path $root ".gitattributes") -Raw
if ($attributes -notmatch "(?m)^\*\.sh\s+text\s+eol=lf") {
    throw ".gitattributes must keep *.sh on LF"
}

$toggleRoot = Join-Path ([System.IO.Path]::GetTempPath()) "set_caveman_$PID"
try {
    New-Item -ItemType Directory -Force -Path (Join-Path $toggleRoot "scripts") | Out-Null
    Copy-Item -LiteralPath (Join-Path $root "scripts/set_caveman.ps1") -Destination (Join-Path $toggleRoot "scripts")
    $toggle = Join-Path $toggleRoot "scripts/set_caveman.ps1"
    & $toggle -Level ultra | Out-Null
    $flagText = Get-Content -LiteralPath (Join-Path $toggleRoot ".agents/caveman.local.md") -Raw
    if ($flagText -notmatch "(?m)^level: ultra\r?$") {
        throw "set_caveman must write the level"
    }
    $ruleText = Get-Content -LiteralPath (Join-Path $toggleRoot ".cursor/rules/caveman.local.mdc") -Raw
    if ($ruleText -notmatch "(?m)^alwaysApply: true\r?$") {
        throw "set_caveman must write the Cursor rule"
    }
    if ((& $toggle -Level status) -ne "ultra") {
        throw "set_caveman status must report the level"
    }
    & $toggle -Level off | Out-Null
    if ((Test-Path -LiteralPath (Join-Path $toggleRoot ".agents/caveman.local.md")) -or (Test-Path -LiteralPath (Join-Path $toggleRoot ".cursor/rules/caveman.local.mdc"))) {
        throw "set_caveman off must remove both files"
    }
}
finally {
    Remove-Item -LiteralPath $toggleRoot -Recurse -Force -ErrorAction SilentlyContinue
}

$hooks = Get-Content -LiteralPath (Join-Path $root ".cursor/hooks.json") -Raw
if ($hooks -notmatch "rtk-rewrite.ps1") {
    throw ".cursor/hooks.json must call the RTK rewrite hook"
}

function Invoke-Hook([string]$Payload) {
    $hook = Join-Path $root ".cursor/hooks/rtk-rewrite.ps1"
    $start = New-Object System.Diagnostics.ProcessStartInfo
    $start.FileName = "powershell"
    $start.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$hook`""
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $process = [System.Diagnostics.Process]::Start($start)
    $process.StandardInput.Write($Payload)
    $process.StandardInput.Close()
    $output = $process.StandardOutput.ReadToEnd()
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) {
        throw "RTK hook exited $($process.ExitCode)"
    }
    return $output.Trim()
}

$missing = Invoke-Hook '{"tool_name":"Shell","tool_input":{"command":"git status"}}'
if ($missing -ne "{}") {
    $parsed = $missing | ConvertFrom-Json
    if ($parsed.permission -ne "allow" -or -not $parsed.updated_input.command) {
        throw "RTK hook must pass through or return a rewritten command"
    }
}
$already = Invoke-Hook '{"tool_name":"Shell","tool_input":{"command":"rtk git status"}}'
if ($already -ne "{}") {
    throw "RTK hook must not wrap a command that already starts with rtk"
}

if ($planText -notmatch "7\. security-review") { throw "delivery plan must end with the final security review" }
$template = Join-Path $root ".agents/skills/autonomous-delivery/RECORD_TEMPLATE.md"
$deliverySkill = Get-Content -LiteralPath (Join-Path $root ".agents/skills/autonomous-delivery/SKILL.md") -Raw
$templateText = Get-Content -LiteralPath $template -Raw
foreach ($gate in @("review-analysis", "rigorous-review", "security-review")) {
    if ($templateText -notmatch [regex]::Escape("| $gate |")) { throw "record template missing $gate" }
    if ($deliverySkill -notmatch [regex]::Escape($gate)) { throw "autonomous-delivery missing $gate" }
}
$checkDelivery = Join-Path $root "scripts/check_delivery.ps1"
& $checkDelivery -Record $template 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) { throw "check_delivery must reject the unfilled template" }
$filled = $templateText -replace "(?m)^<the user's request, verbatim>\r?$", "Cancel a paid order." -replace "(?m)^- <criterion.*$", "- A paid order can be cancelled."
foreach ($pair in @(@("architect", "approved"), @("implement", "done"), @("test", "passed"), @("security", "secure"), @("review-analysis", "accepted"), @("rigorous-review", "accept"), @("security-review", "no issues"))) {
    $filled = $filled -replace ("\| " + [regex]::Escape($pair[0]) + " \| <[^|]*> \|"), ("| " + $pair[0] + " | " + $pair[1] + " |")
}
$recordPath = Join-Path ([System.IO.Path]::GetTempPath()) "delivery_record_$PID.md"
try {
    Set-Content -LiteralPath $recordPath -Value $filled
    & $checkDelivery -Record $recordPath | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "check_delivery must accept a complete record" }
    Set-Content -LiteralPath $recordPath -Value ($filled -replace "\| rigorous-review \| accept \|", "| rigorous-review | reject |")
    & $checkDelivery -Record $recordPath 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { throw "check_delivery must reject a failed gate" }
}
finally {
    Remove-Item -LiteralPath $recordPath -ErrorAction SilentlyContinue
}
foreach ($agent in @(".claude/agents/reviewer.md", ".github/agents/reviewer.agent.md")) {
    if ((Get-Content -LiteralPath (Join-Path $root $agent) -Raw) -notmatch "review-analysis") { throw "$agent must run review-analysis" }
}
if ((Get-Content -LiteralPath (Join-Path $root ".agents/skills/cybersecurity/SKILL.md") -Raw) -notmatch "security-review/SKILL\.md") {
    throw "cybersecurity must own the final security review"
}

$principles = Get-Content -LiteralPath (Join-Path $root ".agents/skills/engineering-principles/PRINCIPLES.md") -Raw
foreach ($needle in @("DES-SRP", "DES-DRY", "DES-KISS", "DES-YAGNI", "DES-LOD", "DES-TDA", "DES-CQS", "DES-GRASP", "DES-CUPID", "ARC-DEP", "TST-FIRST", "SEC-LP", "COL-SMALL", "Tensions and resolutions")) {
    if ($principles -notmatch [regex]::Escape($needle)) { throw "PRINCIPLES.md missing $needle" }
}
foreach ($skill in @("architecture-review", "kotlin-spring", "java-spring", "react-frontend", "rust-backend", "python-backend", "go-backend", "review-analysis", "rigorous-review", "cybersecurity", "autonomous-delivery")) {
    if ((Get-Content -LiteralPath (Join-Path $root ".agents/skills/$skill/SKILL.md") -Raw) -notmatch "engineering-principles") { throw "$skill must link engineering-principles" }
}
if ((Get-Content -LiteralPath (Join-Path $root "AGENTS.md") -Raw) -notmatch "engineering-principles") { throw "AGENTS.md must name engineering-principles" }

& (Join-Path $root "scripts/sync_hosts.ps1") -Check | Out-Null

if ((Get-Content -LiteralPath (Join-Path $root ".gemini/settings.json") -Raw) -notmatch "rtk-rewrite") {
    throw ".gemini/settings.json must call the RTK rewrite hook"
}
$preCommit = Get-Content -LiteralPath (Join-Path $root ".githooks/pre-commit") -Raw
foreach ($needle in @("sync_hosts.sh", "validate_framework.ps1")) {
    if ($preCommit -notmatch [regex]::Escape($needle)) { throw "pre-commit must call $needle" }
}
$workflow = Join-Path $root ".github/workflows/validate.yml"
if ((Test-Path -LiteralPath $workflow) -and ((Get-Content -LiteralPath $workflow -Raw) -notmatch "validate_framework\.ps1")) {
    throw "CI must run the PowerShell validator"
}

$stackNeedles = @{
    "rust"   = @("unwrap", "// SAFETY:", "spawn_blocking", "cargo clippy")
    "python" = @("Type hints", 'bare `except`', "TaskGroup", "pytest")
    "go"     = @("%w", "errors.Is", "context.Context", "go test -race")
}
$claudeIndexText = Get-Content -LiteralPath (Join-Path $root "CLAUDE.md") -Raw
$agentsText = Get-Content -LiteralPath (Join-Path $root "AGENTS.md") -Raw
foreach ($stack in @("rust", "python", "go")) {
    $skillPath = ".agents/skills/$stack-backend/SKILL.md"
    foreach ($file in @(".cursor/rules/$stack.mdc", ".github/instructions/$stack.instructions.md", ".claude/agents/$stack-engineer.md", ".github/agents/$stack-engineer.agent.md")) {
        if ((Get-Content -LiteralPath (Join-Path $root $file) -Raw) -notmatch [regex]::Escape($skillPath)) { throw "$file must point at $skillPath" }
    }
    if ($claudeIndexText -notmatch [regex]::Escape("``$stack-engineer``")) { throw "CLAUDE.md must name $stack-engineer" }
    if ($agentsText -notmatch [regex]::Escape("stacks/$stack/AGENTS.template.md")) { throw "AGENTS.md must list the $stack template" }
    $stackSkill = Get-Content -LiteralPath (Join-Path $root $skillPath) -Raw
    foreach ($needle in $stackNeedles[$stack]) {
        if ($stackSkill -notmatch [regex]::Escape($needle)) { throw "$stack skill missing $needle" }
    }
}
$goPlan = Join-Path ([System.IO.Path]::GetTempPath()) "check_slices_go_$PID.md"
try {
    (Get-Content -LiteralPath (Join-Path $root ".agents/skills/parallel-delivery/PLAN_TEMPLATE.md") -Raw) -replace "Agent: react-engineer", "Agent: go-engineer" | Set-Content -LiteralPath $goPlan
    & $checkSlices -Plan $goPlan | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "check_slices must accept go-engineer" }
}
finally {
    Remove-Item -LiteralPath $goPlan -ErrorAction SilentlyContinue
}

Write-Output "Framework validation passed."
