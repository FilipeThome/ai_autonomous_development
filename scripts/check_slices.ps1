param(
    [Parameter(Mandatory = $true)]
    [string]$Plan,
    [string]$Slice = "",
    [string]$Base = "",
    [string]$Owner = "",
    [switch]$Waves
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Plan)) {
    throw "Plan not found: $Plan"
}

function Split-List([string]$Raw) {
    if ($Raw -eq "-") { return @() }
    return @($Raw -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Test-Wildcard([string]$Glob) { return $Glob -match "[\*\?\[]" }

function Get-FixedPrefix([string]$Glob) {
    $index = $Glob.IndexOfAny([char[]]"*?[")
    if ($index -lt 0) { return $Glob }
    return $Glob.Substring(0, $index)
}

function Test-Overlap([string]$A, [string]$B) {
    $wa = Test-Wildcard $A
    $wb = Test-Wildcard $B
    if (-not $wa -and -not $wb) { return $A -ceq $B }
    if (-not $wa) { return $A -clike $B }
    if (-not $wb) { return $B -clike $A }
    $pa = Get-FixedPrefix $A
    $pb = Get-FixedPrefix $B
    return $pa.StartsWith($pb, [StringComparison]::Ordinal) -or $pb.StartsWith($pa, [StringComparison]::Ordinal)
}

$task = ""
$planBase = ""
$tier = ""
$names = New-Object System.Collections.Generic.List[string]
$slices = @{}
$current = $null

foreach ($line in Get-Content -LiteralPath $Plan) {
    if ($line -match "^# Plan:\s*(.+?)\s*$") { $task = $Matches[1]; continue }
    if ($line -match "^## Slice:\s*(.+?)\s*$") {
        $current = $Matches[1]
        if ($slices.ContainsKey($current)) { throw "Duplicate slice: $current" }
        $names.Add($current)
        $slices[$current] = @{ Agent = ""; Owns = ""; Depends = "" }
        continue
    }
    if ($line -match "^(Base|Tier|Agent|Owns|Depends):\s*(.*?)\s*$") {
        $key = $Matches[1]
        $value = $Matches[2]
        if ($null -eq $current) {
            if ($key -eq "Base") { $planBase = $value }
            if ($key -eq "Tier") { $tier = $value }
        }
        elseif ($key -in @("Agent", "Owns", "Depends")) {
            $slices[$current][$key] = $value
        }
    }
}

function Test-Owns([string]$Name, [string]$Path) {
    foreach ($glob in Split-List $slices[$Name].Owns) {
        if ($Path -clike $glob) { return $true }
    }
    return $false
}

$errors = New-Object System.Collections.Generic.List[string]
if (-not $task) { $errors.Add("Missing '# Plan: <task-id>'") }
if (-not $planBase) { $errors.Add("Missing 'Base: <integration-branch>'") }
$caps = @{ S = 1; M = 3; L = 5 }
$cap = 0
if ($caps.ContainsKey($tier)) { $cap = $caps[$tier] } else { $errors.Add("Tier must be S, M, or L") }
if ($names.Count -eq 0) { $errors.Add("No slices") }
if ($cap -gt 0 -and $names.Count -gt $cap) { $errors.Add("Tier $tier allows $cap slices, plan has $($names.Count)") }

foreach ($name in $names) {
    $s = $slices[$name]
    if ($s.Agent -notin @("kotlin-engineer", "java-engineer", "react-engineer", "rust-engineer", "python-engineer", "go-engineer", "diagnostics")) {
        $errors.Add("Slice ${name}: Agent must be kotlin-engineer, java-engineer, react-engineer, rust-engineer, python-engineer, go-engineer, or diagnostics")
    }
    if (-not $s.Owns) { $errors.Add("Slice ${name}: Owns is empty") }
    if (-not $s.Depends) { $errors.Add("Slice ${name}: Depends is missing (use -)") }
    foreach ($dep in Split-List $s.Depends) {
        if (-not $slices.ContainsKey($dep)) { $errors.Add("Slice $name depends on unknown slice $dep") }
    }
}

for ($i = 0; $i -lt $names.Count; $i++) {
    for ($j = $i + 1; $j -lt $names.Count; $j++) {
        $a = $names[$i]
        $b = $names[$j]
        foreach ($ga in Split-List $slices[$a].Owns) {
            foreach ($gb in Split-List $slices[$b].Owns) {
                if (Test-Overlap $ga $gb) { $errors.Add("Slices $a and $b overlap: '$ga' and '$gb'") }
            }
        }
    }
}

$waveOf = @{}
$waveList = New-Object System.Collections.Generic.List[object]
if ($errors.Count -eq 0) {
    $wave = 0
    while ($waveOf.Count -lt $names.Count) {
        $wave++
        $members = @($names | Where-Object {
                $name = $_
                if ($waveOf.ContainsKey($name)) { return $false }
                foreach ($dep in Split-List $slices[$name].Depends) {
                    if (-not $waveOf.ContainsKey($dep) -or $waveOf[$dep] -ge $wave) { return $false }
                }
                return $true
            })
        if ($members.Count -eq 0) { $errors.Add("Dependency cycle among unplaced slices"); break }
        foreach ($m in $members) { $waveOf[$m] = $wave }
        $waveList.Add($members)
    }
    if ($errors.Count -eq 0 -and $slices.ContainsKey("contract")) {
        $first = @($waveList[0])
        if ($first.Count -ne 1 -or $first[0] -ne "contract") { $errors.Add("Slice contract must run alone in wave 1") }
    }
}

if ($errors.Count -gt 0) {
    $message = "Plan rejected: $Plan`n" + (($errors | ForEach-Object { " - $_" }) -join "`n")
    Write-Error $message -ErrorAction Continue
    exit 1
}

if ($Owner) {
    $path = $Owner -replace "\\", "/"
    foreach ($name in $names) {
        if (Test-Owns $name $path) { Write-Output $name; exit 0 }
    }
    Write-Output "none"
    exit 0
}

if ($Slice) {
    if (-not $slices.ContainsKey($Slice)) { throw "Unknown slice: $Slice" }
    $ref = if ($Base) { $Base } else { $planBase }
    $changed = & git diff --name-only --no-renames "$ref...HEAD"
    if ($LASTEXITCODE -ne 0) { throw "git diff failed for $ref...HEAD" }
    $outside = @($changed | Where-Object { $_ -and -not $_.StartsWith(".agents/plans/") -and -not (Test-Owns $Slice $_) })
    if ($outside.Count -gt 0) {
        Write-Error ("Slice $Slice wrote outside Owns:`n" + (($outside | ForEach-Object { " - $_" }) -join "`n")) -ErrorAction Continue
        exit 1
    }
    Write-Output "Slice $Slice stays inside Owns."
    exit 0
}

Write-Output "Plan accepted: $task, tier $tier, $($names.Count) slice(s), base $planBase"
if ($Waves) {
    $top = $null
    try { $top = & git rev-parse --show-toplevel 2>$null } catch { $top = $null }
    $repo = if ($top) { Split-Path -Leaf $top } else { Split-Path -Leaf (Get-Location) }
    $n = 0
    foreach ($members in $waveList) {
        $n++
        Write-Output "Wave ${n}: $(@($members) -join ', ')"
        foreach ($m in $members) {
            Write-Output "  git worktree add ../$repo-$task-$m -b agent/$task/$m $planBase    # $($slices[$m].Agent)"
        }
    }
    Write-Output "Create a wave's worktrees only after the previous wave is merged into $planBase."
}
exit 0
