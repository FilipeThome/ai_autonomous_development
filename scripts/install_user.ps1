# Installs this repository's skills, agents, MCP servers, and RTK hooks for the local user's Claude Code and Cursor.
# Idempotent. Rerun after a pull or after moving the repository. -Check reports drift and exits 1 without writing.
param(
    [switch]$Check,
    [string[]]$Keep,
    [switch]$IfInstalled,
    [string]$UserHome = $HOME
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Split-Path -Parent $PSScriptRoot)).Path
$utf8 = New-Object System.Text.UTF8Encoding($false)
$marker = "<!-- Installed by scripts/install_user.ps1 from"
$manifestPath = Join-Path $UserHome ".claude/ai_autonomous_development.json"
$realHome = [System.IO.Path]::GetFullPath($UserHome).TrimEnd('\', '/') -ieq [System.IO.Path]::GetFullPath($HOME).TrimEnd('\', '/')
$onWindows = ($PSVersionTable.PSVersion.Major -lt 6) -or $IsWindows
$script:drift = New-Object System.Collections.Generic.List[string]
$script:backupDir = $null

$saved = $null
if (Test-Path -LiteralPath $manifestPath) { $saved = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json }
if ($IfInstalled) {
    # Git hooks refresh only an existing install of this clone, or of a clone that was moved away.
    if (-not $saved) { exit 0 }
    if ($saved.repo -ne $root -and (Test-Path -LiteralPath $saved.repo)) { exit 0 }
}

$keepNames = @()
if ($Keep) { $keepNames = @(($Keep -join ",") -split "[,; ]+" | Where-Object { $_ }) }
if (-not $PSBoundParameters.ContainsKey("Keep") -and $saved -and $saved.keep) { $keepNames = @($saved.keep) }

function Note([string]$Message) {
    if ($Check) { $script:drift.Add($Message) } else { Write-Output $Message }
}

function Backup([string]$Path, [string]$Label) {
    if (-not $script:backupDir) {
        $script:backupDir = Join-Path $UserHome (".claude/backups/ai_autonomous_development-" + (Get-Date -Format "yyyyMMdd-HHmmss"))
        New-Item -ItemType Directory -Force -Path $script:backupDir | Out-Null
    }
    Move-Item -LiteralPath $Path -Destination (Join-Path $script:backupDir $Label)
}

function Write-Text([string]$Path, [string]$Text) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
    [System.IO.File]::WriteAllText($Path, $Text, $utf8)
}

function Read-Text([string]$Path) {
    return ([System.IO.File]::ReadAllText($Path) -replace "`r", "")
}

function Get-FrontMatter([string]$Text) {
    $lines = $Text -split "`n"
    $result = @{ fields = @{}; tools = @(); head = @(); body = "" }
    if ($lines[0] -ne "---") { $result.body = $Text; return $result }
    $end = [Array]::IndexOf($lines, "---", 1)
    if ($end -lt 0) { throw "Unclosed front matter" }
    $inTools = $false
    for ($i = 1; $i -lt $end; $i++) {
        $line = $lines[$i]
        $result.head += $line
        if ($line -match "^tools:\s*$") { $inTools = $true; continue }
        if ($inTools -and $line -match "^\s+-\s+(.+)$") { $result.tools += $Matches[1].Trim(); continue }
        $inTools = $false
        if ($line -match "^([A-Za-z_-]+):\s*(.*)$") { $result.fields[$Matches[1]] = $Matches[2] }
    }
    if ($end + 1 -lt $lines.Count) { $result.body = ($lines[($end + 1)..($lines.Count - 1)] -join "`n") }
    return $result
}

function Get-LinkTarget($Item) {
    if (-not $Item -or -not $Item.LinkType) { return $null }
    return [System.IO.Path]::GetFullPath(([string]@($Item.Target)[0]).TrimEnd('\', '/'))
}

function Sync-Skills([string]$Dir, [string]$Tool) {
    $skillsRoot = Join-Path $root ".agents/skills"
    $wanted = @{}
    foreach ($skill in Get-ChildItem -LiteralPath $skillsRoot -Directory) {
        if (Test-Path -LiteralPath (Join-Path $skill.FullName "SKILL.md")) { $wanted[$skill.Name] = $skill.FullName }
    }
    if (-not $Check) { New-Item -ItemType Directory -Force -Path $Dir | Out-Null }
    foreach ($name in ($wanted.Keys | Sort-Object)) {
        $link = Join-Path $Dir $name
        $item = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
        $current = Get-LinkTarget $item
        if ($current -ieq $wanted[$name]) { continue }
        if ($item -and -not $item.LinkType -and $keepNames -contains $name) { continue }
        Note "$Tool skill $name -> $($wanted[$name])"
        if ($Check) { continue }
        if ($item -and $item.LinkType) { $item.Delete() }
        elseif ($item) { Backup $link "$Tool-skill-$name" }
        if ($onWindows) { New-Item -ItemType Junction -Path $link -Target $wanted[$name] | Out-Null }
        else { New-Item -ItemType SymbolicLink -Path $link -Target $wanted[$name] | Out-Null }
    }
    if (-not (Test-Path -LiteralPath $Dir)) { return }
    foreach ($item in Get-ChildItem -LiteralPath $Dir -Force | Where-Object { $_.LinkType }) {
        $target = Get-LinkTarget $item
        $ours = $target -and $target.StartsWith($skillsRoot, [StringComparison]::OrdinalIgnoreCase)
        if ($wanted.ContainsKey($item.Name) -and $target -ieq $wanted[$item.Name]) { continue }
        if ($ours) {
            Note "$Tool skill $($item.Name) removed (no SKILL.md in the repository)"
            if (-not $Check) { $item.Delete() }
        } elseif (-not (Test-Path -LiteralPath $target)) {
            Write-Warning "$Tool skill link $($item.FullName) is broken ($target); not created by this script"
        }
    }
}

function Convert-Agent([string]$Source, [string]$Tool, [string]$SkillDir) {
    $meta = Get-FrontMatter (Read-Text $Source)
    $name = $meta.fields["name"]
    if (-not $name -or -not $meta.fields["description"]) { throw "$Source lacks name or description" }
    $writes = @($meta.tools | Where-Object { $_ -in @("Edit", "Write", "MultiEdit") }).Count -gt 0
    if ($Tool -eq "cursor") {
        $head = @("name: $name", "description: $($meta.fields["description"])", "model: inherit")
        if (-not $writes) { $head += "readonly: true" }
    } else {
        $head = $meta.head
    }
    $body = $meta.body -replace "\.agents/skills/", "$SkillDir/"
    $sourceName = Split-Path -Leaf $Source
    $note = @(
        "$marker $root/.claude/agents/$sourceName. Do not edit; rerun the script. -->",
        "",
        "Skills live in ``$SkillDir/``. Other relative paths such as ``memory/``, ``scripts/``, ``stacks/``, and ``.agents/runs/`` are relative to the project root. When the project lacks ``scripts/`` or ``stacks/``, use the copy under ``$root``. A missing memory file is not a failure."
    )
    $text = (@("---") + $head + @("---") + $note) -join "`n"
    $text += "`n" + $body
    if (-not $text.EndsWith("`n")) { $text += "`n" }
    return @{ name = $name; text = $text }
}

function Sync-Agents([string]$Dir, [string]$Tool, [string]$SkillDir) {
    $wanted = @{}
    foreach ($agent in Get-ChildItem -LiteralPath (Join-Path $root ".claude/agents") -Filter "*.md") {
        $converted = Convert-Agent $agent.FullName $Tool $SkillDir
        $wanted[$converted.name] = $converted.text
    }
    if (Test-Path -LiteralPath $Dir) {
        foreach ($file in Get-ChildItem -LiteralPath $Dir -Filter "*.md" -File) {
            $text = Read-Text $file.FullName
            # A foreign file with broken front matter has no name; it must not stop the install.
            try { $name = [string](Get-FrontMatter $text).fields["name"] } catch { $name = "" }
            $ours = $text.Contains("$marker $root/")
            if ($wanted.ContainsKey($name) -and $file.Name -eq "$name.md") { continue }
            if ($ours) {
                Note "$Tool agent $($file.Name) removed (not in the repository)"
                if (-not $Check) { Remove-Item -LiteralPath $file.FullName }
            } elseif ($wanted.ContainsKey($name)) {
                Note "$Tool agent $($file.Name) replaced by $name.md (same name)"
                if (-not $Check) { Backup $file.FullName "$Tool-agent-$($file.Name)" }
            }
        }
    }
    foreach ($name in ($wanted.Keys | Sort-Object)) {
        $path = Join-Path $Dir "$name.md"
        if (Test-Path -LiteralPath $path) {
            $text = Read-Text $path
            if ($text -eq $wanted[$name]) { continue }
            Note "$Tool agent $name.md updated"
            if ($Check) { continue }
            if (-not $text.Contains("$marker $root/")) { Backup $path "$Tool-agent-$name.md" }
        } else {
            Note "$Tool agent $name.md added"
            if ($Check) { continue }
        }
        Write-Text $path $wanted[$name]
    }
}

function Get-RepoServers {
    $servers = (Get-Content -LiteralPath (Join-Path $root ".mcp.json") -Raw | ConvertFrom-Json).mcpServers
    return @($servers.PSObject.Properties | ForEach-Object { @{ name = $_.Name; spec = $_.Value } })
}

function Sync-CursorMcp {
    $path = Join-Path $UserHome ".cursor/mcp.json"
    $config = if (Test-Path -LiteralPath $path) { Get-Content -LiteralPath $path -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
    if (-not $config.PSObject.Properties["mcpServers"]) { $config | Add-Member -MemberType NoteProperty -Name mcpServers -Value ([pscustomobject]@{}) }
    $changed = $false
    foreach ($server in Get-RepoServers) {
        if ($config.mcpServers.PSObject.Properties[$server.name]) { continue }
        Note "cursor MCP $($server.name) added"
        $config.mcpServers | Add-Member -MemberType NoteProperty -Name $server.name -Value $server.spec
        $changed = $true
    }
    if ($changed -and -not $Check) { Write-Text $path (($config | ConvertTo-Json -Depth 20) + "`n") }
}

function Sync-ClaudeMcp {
    $claude = Get-Command claude -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $claude) { Write-Warning "claude CLI not on PATH; skipped Claude MCP servers"; return }
    # Read user-scope names from ~/.claude.json: "claude mcp get" starts each server, which stalls the git hooks.
    # The file has keys that differ only in case, which PowerShell 5.1 ConvertFrom-Json rejects, hence the serializer.
    $existing = @()
    $claudeJson = Join-Path $UserHome ".claude.json"
    if (Test-Path -LiteralPath $claudeJson) {
        $raw = [System.IO.File]::ReadAllText($claudeJson)
        if ($PSVersionTable.PSVersion.Major -ge 6) {
            $parsed = $raw | ConvertFrom-Json -AsHashtable
        } else {
            Add-Type -AssemblyName System.Web.Extensions
            $serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
            $serializer.MaxJsonLength = [int]::MaxValue
            $parsed = $serializer.DeserializeObject($raw)
        }
        if ($parsed.ContainsKey("mcpServers") -and $parsed["mcpServers"]) { $existing = @($parsed["mcpServers"].Keys) }
    }
    $ErrorActionPreference = "Continue"
    Push-Location $UserHome
    try {
        foreach ($server in Get-RepoServers) {
            if (-not $server.spec.command) { Write-Warning "MCP $($server.name) is not a command server; skipped"; continue }
            if ($existing -ccontains $server.name) { continue }
            Note "claude MCP $($server.name) added (user scope)"
            if ($Check) { continue }
            & $claude.Source mcp add -s user $server.name "--" $server.spec.command @($server.spec.args) | Out-Host
        }
    } finally { Pop-Location }
}

function Sync-Rtk {
    $rtk = Get-Command rtk -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $rtk) { Write-Warning "rtk not on PATH; project hooks no-op until it is installed (scripts/setup_rtk.ps1)"; return }
    $claudeSettings = Join-Path $UserHome ".claude/settings.json"
    if (-not ((Test-Path -LiteralPath $claudeSettings) -and (Read-Text $claudeSettings).Contains("rtk hook claude"))) {
        Note "claude RTK hook registered (rtk init -g)"
        if (-not $Check) { & $rtk.Source init -g --hook-only --auto-patch | Out-Host }
    }
    $hooksPath = Join-Path $UserHome ".cursor/hooks.json"
    if (-not ((Test-Path -LiteralPath $hooksPath) -and (Read-Text $hooksPath).Contains("rtk hook cursor"))) {
        Note "cursor RTK hook registered (rtk init -g --agent cursor)"
        if (-not $Check) { & $rtk.Source init -g --agent cursor --hook-only --auto-patch | Out-Host }
    }
}

function Remove-LegacyCursorHook {
    # Older installs added a relative rtk-rewrite.ps1 hook next to the native "rtk hook cursor"; both rewrite the same command.
    $path = Join-Path $UserHome ".cursor/hooks.json"
    if (-not (Test-Path -LiteralPath $path)) { return }
    $config = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    $pre = @($config.hooks.preToolUse)
    if (-not ($pre | Where-Object { $_.command -match "^rtk hook cursor" })) { return }
    $kept = @($pre | Where-Object { $_.command -notmatch "rtk-rewrite\.(ps1|sh)" })
    if ($kept.Count -eq $pre.Count) { return }
    Note "cursor legacy rtk-rewrite hook removed (duplicates rtk hook cursor)"
    if ($Check) { return }
    Copy-Item -LiteralPath $path -Destination "$path.tmp"
    Backup "$path.tmp" "cursor-hooks.json"
    $config.hooks.preToolUse = $kept
    Write-Text $path (($config | ConvertTo-Json -Depth 20) + "`n")
}

$claudeSkills = (Join-Path $UserHome ".claude/skills") -replace "\\", "/"
$cursorSkills = (Join-Path $UserHome ".cursor/skills") -replace "\\", "/"

if (-not $Check) {
    # Record the clone and keep list first, so a later failed step cannot lose -Keep on the next run.
    $manifest = [ordered]@{ repo = $root; keep = @($keepNames); installed = (Get-Date -Format "o") }
    Write-Text $manifestPath (($manifest | ConvertTo-Json) + "`n")
}

Sync-Skills (Join-Path $UserHome ".claude/skills") "claude"
Sync-Skills (Join-Path $UserHome ".cursor/skills") "cursor"
Sync-Agents (Join-Path $UserHome ".claude/agents") "claude" $claudeSkills
Sync-Agents (Join-Path $UserHome ".cursor/agents") "cursor" $cursorSkills
Sync-CursorMcp
Remove-LegacyCursorHook
if ($realHome) {
    Sync-ClaudeMcp
    Sync-Rtk
} else {
    Write-Output "UserHome is not the current home; skipped claude mcp and rtk init."
}

if ($Check) {
    if ($script:drift.Count -gt 0) {
        $script:drift | ForEach-Object { Write-Output "drift: $_" }
        Write-Output "User install is out of date. Run scripts/install_user.ps1"
        exit 1
    }
    Write-Output "User install is in sync with $root."
    exit 0
}

if ($script:backupDir) { Write-Output "Backup: $($script:backupDir)" }
Write-Output "User install is in sync with $root. Restart Claude Code and Cursor."
