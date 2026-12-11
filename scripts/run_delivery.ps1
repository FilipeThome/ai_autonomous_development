param(
    [Parameter(Mandatory = $true)]
    [string]$Task,
    [string]$LogFile = "",
    [string]$Plan = "",
    [string]$Record = ""
)

$ErrorActionPreference = "Stop"

Write-Output "Delivery plan for: $Task"
Write-Output "Gates are sequential. Start the next gate only after the current one passes. Only implementers of one wave run in parallel."
Write-Output "This script prints the gates. It does not launch a model."

if ($LogFile) {
    Write-Output "0. diagnostics - analyze $LogFile before editing"
}

Write-Output "0b. record - copy .agents/skills/autonomous-delivery/RECORD_TEMPLATE.md to .agents/runs/<task-id>.md; write the request and acceptance criteria"
Write-Output "1. architect - analyze requirements, choose style and patterns (.agents/skills/architecture-patterns), approve boundaries; threat model when security-relevant"
Write-Output "1b. size - tier S has one implementer; tier M or L needs a slice plan (.agents/skills/parallel-delivery/SKILL.md)"
Write-Output "2. implement - kotlin-engineer, java-engineer, react-engineer, rust-engineer, python-engineer, or go-engineer. Keep existing Kotlin; no stack is ported to another."
if ($Plan) {
    & (Join-Path $PSScriptRoot "check_slices.ps1") -Plan $Plan -Waves
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Output "2b. integrate - integrator checks each slice with check_slices -Slice, then merges wave by wave"
}
Write-Output "3. test - run the stack test command and return failures to the implementer that owns the failing file"
Write-Output "4. security - security-engineer hunts vulnerabilities when a trust boundary changed (.agents/skills/cybersecurity/SKILL.md)"
Write-Output "5. review-analysis - reviewer checks code against the request, the decision, and itself (.agents/skills/review-analysis/SKILL.md)"
Write-Output "6. rigorous-review - reviewer runs the code-review and security-review stages (.agents/skills/rigorous-review/SKILL.md)"
Write-Output "7. security-review - final security review of the branch diff (.agents/skills/security-review/SKILL.md)"
Write-Output "On any failure: fix in the owning slice, then rerun gates 3 to 7. Stop after three failed loops of one gate."
Write-Output "Done: every row of .agents/runs/<task-id>.md passes check_delivery, and memory is updated when a new pattern appeared."
if ($Record) {
    & (Join-Path $PSScriptRoot "check_delivery.ps1") -Record $Record
    exit $LASTEXITCODE
}
