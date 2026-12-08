param(
    [Parameter(Mandatory = $true)]
    [string]$Task,
    [string]$LogFile = "",
    [string]$Plan = ""
)

$ErrorActionPreference = "Stop"

Write-Output "Delivery plan for: $Task"
Write-Output "Gates are sequential. Start the next gate only after the current one passes. Only implementers of one wave run in parallel."
Write-Output "This script prints the gates. It does not launch a model."

if ($LogFile) {
    Write-Output "0. diagnostics - analyze $LogFile before editing"
}

Write-Output "1. architect - approve boundaries before code, except a small fix inside an existing boundary"
Write-Output "1b. size - tier S has one implementer; tier M or L needs a slice plan (.agents/skills/parallel-delivery/SKILL.md)"
Write-Output "2. implement - kotlin-engineer, java-engineer, or react-engineer. Keep existing Kotlin."
if ($Plan) {
    & (Join-Path $PSScriptRoot "check_slices.ps1") -Plan $Plan -Waves
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Output "2b. integrate - integrator checks each slice with check_slices -Slice, then merges wave by wave"
}
Write-Output "3. test - run the stack test command and return failures to the implementer that owns the failing file"
Write-Output "4. review - reject architecture, test, or memory-rule failures"
Write-Output "Done: build succeeds, tests passed, boundaries hold, memory updated when a new pattern appeared."
