$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
git -C $root config core.hooksPath .githooks
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Output "Git hooks enabled from .githooks (core.hooksPath)."
