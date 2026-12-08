param(
    [ValidateSet("lite", "full", "ultra", "off", "status")]
    [string]$Level = "status"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$flag = Join-Path $root ".agents/caveman.local.md"
$rule = Join-Path $root ".cursor/rules/caveman.local.mdc"
$utf8 = New-Object System.Text.UTF8Encoding($false)

switch ($Level) {
    "status" {
        if (Test-Path -LiteralPath $flag) {
            $line = Select-String -LiteralPath $flag -Pattern "^level:\s*(\S+)" | Select-Object -First 1
            Write-Output $line.Matches[0].Groups[1].Value
        } else {
            Write-Output "off"
        }
    }
    "off" {
        Remove-Item -LiteralPath $flag, $rule -ErrorAction SilentlyContinue
        Write-Output "caveman: off"
    }
    default {
        $flagText = @(
            "# Caveman",
            "",
            "level: $Level",
            "",
            "Caveman is on for this clone. Follow ``.agents/skills/caveman/SKILL.md`` at this level for reply prose. Turn it off with ``scripts/set_caveman.sh off`` or ``scripts/set_caveman.ps1 -Level off``."
        ) -join "`n"
        $ruleText = @(
            "---",
            "description: Caveman reply style is on for this clone",
            "alwaysApply: true",
            "---",
            "",
            "# Caveman",
            "",
            "Level: $Level. Follow ``.agents/skills/caveman/SKILL.md`` for reply prose. The user can switch the level or say `"normal mode`" per message."
        ) -join "`n"
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $flag), (Split-Path -Parent $rule) | Out-Null
        [System.IO.File]::WriteAllText($flag, $flagText + "`n", $utf8)
        [System.IO.File]::WriteAllText($rule, $ruleText + "`n", $utf8)
        Write-Output "caveman: $Level (start a new chat)"
    }
}
