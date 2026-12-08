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
    ".cursor/rules/orchestrator.mdc",
    ".cursor/rules/kotlin-spring.mdc",
    ".cursor/rules/java.mdc",
    ".cursor/rules/react.mdc",
    ".cursor/rules/rigorous-review.mdc",
    ".cursor/rules/ub-mode.mdc",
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
    "diagnostics-self-heal",
    "token-economy",
    "rigorous-review",
    "parallel-delivery",
    "ub-mode",
    "caveman"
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
foreach ($word in @("Kotlin", "Java", "React", "ai_autonomous_development", "ub-mode", "caveman.local.md")) {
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

Write-Output "Framework validation passed."
