param(
    [Parameter(Mandatory = $true)]
    [string]$Record
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path -LiteralPath $Record)) { throw "Record not found: $Record" }

$order = @("architect", "implement", "test", "security", "review-analysis", "rigorous-review", "security-review")
$allow = @{
    "architect"       = "^(approved|skipped: .+)$"
    "implement"       = "^done$"
    "test"            = "^passed$"
    "security"        = "^(secure|skipped: .+)$"
    "review-analysis" = "^accepted$"
    "rigorous-review" = "^accept$"
    "security-review" = "^(no issues|no critical or high)$"
}

$section = ""
$request = $false
$acceptance = 0
$seen = 0
$errors = @()
foreach ($line in (([System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $Record)) -replace "`r", "") -split "`n")) {
    if ($line -match "^## (.+)$") { $section = $Matches[1]; continue }
    if ($section -eq "Request" -and $line.Trim() -ne "" -and $line -notmatch "^<.*>$") { $request = $true }
    if ($section -eq "Acceptance" -and $line -match "^- " -and $line -notmatch "^- <") { $acceptance++ }
    if ($section -eq "Gates" -and $line -match "^\|") {
        $cells = $line.Split("|")
        $gate = $cells[1].Trim()
        $verdict = $cells[2].Trim()
        if ($gate -eq "Gate" -or $gate -match "^-+$") { continue }
        $seen++
        if ($seen -gt $order.Count -or $gate -ne $order[$seen - 1]) {
            $errors += "Gate $seen must be $($order[$seen - 1]), found $gate"
            continue
        }
        if ($verdict -notmatch $allow[$gate]) {
            $errors += "$gate has verdict `"$verdict`"; expected $($allow[$gate])"
        }
    }
}
if (-not $request) { $errors += "Request is empty" }
if ($acceptance -eq 0) { $errors += "Acceptance has no criterion" }
if ($seen -ne $order.Count) { $errors += "Gates table has $seen of $($order.Count) gates" }

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { [Console]::Error.WriteLine($_) }
    exit 1
}
Write-Output "Delivery complete: every gate passed in order."
exit 0
