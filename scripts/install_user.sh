#!/usr/bin/env bash
# Installs this repository's skills, agents, MCP servers, and RTK hooks for the local user's Claude Code and Cursor.
# Idempotent. Rerun after a pull or after moving the repository. --check reports drift and exits 1 without writing.
set -euo pipefail

usage() {
  echo "Usage: scripts/install_user.sh [--check] [--keep name[,name]] [--if-installed] [--user-home dir]" >&2
  exit 2
}

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    # Windows needs junctions, which only the PowerShell script creates.
    args=()
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --check|-Check) args+=(-Check) ;;
        --if-installed|-IfInstalled) args+=(-IfInstalled) ;;
        --keep|-Keep) args+=(-Keep "${2:?}"); shift ;;
        --user-home|-UserHome) args+=(-UserHome "$(cygpath -w "${2:?}")"); shift ;;
        *) usage ;;
      esac
      shift
    done
    ps=powershell.exe
    command -v pwsh >/dev/null 2>&1 && ps=pwsh
    exec "$ps" -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$root/scripts/install_user.ps1")" "${args[@]}"
    ;;
esac

check=false
if_installed=false
keep=""
keep_given=false
home="$HOME"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --check|-Check) check=true ;;
    --if-installed|-IfInstalled) if_installed=true ;;
    --keep|-Keep) keep="${2:?}"; keep_given=true; shift ;;
    --user-home|-UserHome) home="${2:?}"; shift ;;
    *) usage ;;
  esac
  shift
done

manifest="$home/.claude/ai_autonomous_development.json"
marker="<!-- Installed by scripts/install_user.ps1 from"
drift=0
backup_dir=""

if $if_installed; then
  # Git hooks refresh only an existing install of this clone, or of a clone that was moved away.
  [[ -f "$manifest" ]] || exit 0
  saved_repo="$(tr -d '\r\n' <"$manifest" | sed -n 's/.*"repo": *"\([^"]*\)".*/\1/p')"
  [[ "$saved_repo" != "$root" && -d "$saved_repo" ]] && exit 0
fi
if ! $keep_given && [[ -f "$manifest" ]]; then
  keep="$(tr -d '\r\n ' <"$manifest" | sed -n 's/.*"keep":\[\([^]]*\)\].*/\1/p' | tr -d '"')"
fi
keep=" $(echo "$keep" | tr ',;' '  ') "

note() {
  if $check; then echo "drift: $1"; drift=1; else echo "$1"; fi
}

backup() {
  if [[ -z "$backup_dir" ]]; then
    backup_dir="$home/.claude/backups/ai_autonomous_development-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$backup_dir"
  fi
  mv "$1" "$backup_dir/$2"
}

field() {
  tr -d '\r' <"$2" | awk -v key="$1" '
    done { next }
    NR == 1 && $0 == "---" { inside = 1; next }
    inside && $0 == "---" { done = 1; next }
    inside && !found && index($0, key ":") == 1 { sub("^" key ":[[:space:]]*", ""); print; found = 1 }'
}

sync_skills() {
  local dir="$1" tool="$2" skill name link
  $check || mkdir -p "$dir"
  for skill in "$root"/.agents/skills/*/; do
    skill="${skill%/}"
    name="$(basename "$skill")"
    [[ -f "$skill/SKILL.md" ]] || continue
    link="$dir/$name"
    [[ -L "$link" && "$(readlink "$link")" == "$skill" ]] && continue
    [[ -e "$link" && ! -L "$link" && "$keep" == *" $name "* ]] && continue
    note "$tool skill $name -> $skill"
    $check && continue
    if [[ -L "$link" ]]; then rm "$link"; elif [[ -e "$link" ]]; then backup "$link" "$tool-skill-$name"; fi
    ln -s "$skill" "$link"
  done
  [[ -d "$dir" ]] || return 0
  for link in "$dir"/*; do
    [[ -L "$link" ]] || continue
    local target
    target="$(readlink "$link")"
    if [[ "$target" == "$root/.agents/skills/"* && ! -f "$target/SKILL.md" ]]; then
      note "$tool skill $(basename "$link") removed (no SKILL.md in the repository)"
      $check || rm "$link"
    elif [[ ! -e "$target" ]]; then
      echo "warning: $tool skill link $link is broken ($target); not created by this script" >&2
    fi
  done
}

convert_agent() {
  local src="$1" tool="$2" skill_dir="$3" name desc
  name="$(field name "$src")"
  desc="$(field description "$src")"
  [[ -n "$name" && -n "$desc" ]] || { echo "$src lacks name or description" >&2; exit 1; }
  echo "---"
  if [[ "$tool" == cursor ]]; then
    printf 'name: %s\ndescription: %s\nmodel: inherit\n' "$name" "$desc"
    tr -d '\r' <"$src" | awk 'NR > 1 && $0 == "---" { exit } /^[[:space:]]+-[[:space:]]+(Edit|Write|MultiEdit)[[:space:]]*$/ { w = 1 } END { if (!w) print "readonly: true" }'
  else
    tr -d '\r' <"$src" | awk 'NR == 1 { next } $0 == "---" { exit } { print }'
  fi
  echo "---"
  echo "$marker $root/.claude/agents/$(basename "$src"). Do not edit; rerun the script. -->"
  echo
  echo "Skills live in \`$skill_dir/\`. Other relative paths such as \`memory/\`, \`scripts/\`, \`stacks/\`, and \`.agents/runs/\` are relative to the project root. When the project lacks \`scripts/\` or \`stacks/\`, use the copy under \`$root\`. A missing memory file is not a failure."
  tr -d '\r' <"$src" | awk 'n >= 2 { print; next } $0 == "---" { n++ }' | sed "s#\.agents/skills/#$skill_dir/#g"
}

sync_agents() {
  local dir="$1" tool="$2" skill_dir="$3" src name file text tmp
  tmp="$(mktemp -d)"
  for src in "$root"/.claude/agents/*.md; do
    name="$(field name "$src")"
    convert_agent "$src" "$tool" "$skill_dir" >"$tmp/$name.md"
  done
  if [[ -d "$dir" ]]; then
    for file in "$dir"/*.md; do
      [[ -f "$file" ]] || continue
      name="$(field name "$file")"
      [[ -n "$name" && -f "$tmp/$name.md" && "$(basename "$file")" == "$name.md" ]] && continue
      if grep -qF "$marker $root/" "$file"; then
        note "$tool agent $(basename "$file") removed (not in the repository)"
        $check || rm "$file"
      elif [[ -n "$name" && -f "$tmp/$name.md" ]]; then
        note "$tool agent $(basename "$file") replaced by $name.md (same name)"
        $check || backup "$file" "$tool-agent-$(basename "$file")"
      fi
    done
  fi
  $check || mkdir -p "$dir"
  for text in "$tmp"/*.md; do
    file="$dir/$(basename "$text")"
    if [[ -f "$file" ]]; then
      cmp -s "$file" "$text" && continue
      note "$tool agent $(basename "$text") updated"
      $check && continue
      grep -qF "$marker $root/" "$file" || backup "$file" "$tool-agent-$(basename "$text")"
    else
      note "$tool agent $(basename "$text") added"
      $check && continue
    fi
    cp "$text" "$file"
  done
  rm -rf "$tmp"
}

sync_cursor_mcp() {
  if ! command -v python3 >/dev/null 2>&1; then
    echo "warning: python3 not found; skipped Cursor MCP servers" >&2
    return 0
  fi
  local added
  added="$(python3 - "$root/.mcp.json" "$home/.cursor/mcp.json" "$check" <<'PY'
import json, os, sys
repo, path, check = sys.argv[1], sys.argv[2], sys.argv[3] == "true"
servers = json.load(open(repo))["mcpServers"]
config = json.load(open(path)) if os.path.exists(path) else {}
mine = config.setdefault("mcpServers", {})
added = [name for name in servers if name not in mine]
for name in added:
    mine[name] = servers[name]
if added and not check:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(config, f, indent=2)
        f.write("\n")
print("\n".join(added))
PY
)"
  local name
  for name in $added; do note "cursor MCP $name added"; done
}

remove_legacy_cursor_hook() {
  local path="$home/.cursor/hooks.json"
  [[ -f "$path" ]] && grep -q "rtk hook cursor" "$path" && grep -q "rtk-rewrite" "$path" || return 0
  command -v python3 >/dev/null 2>&1 || { echo "warning: python3 not found; legacy rtk-rewrite hook left in $path" >&2; return 0; }
  note "cursor legacy rtk-rewrite hook removed (duplicates rtk hook cursor)"
  $check && return 0
  cp "$path" "$path.tmp"
  backup "$path.tmp" cursor-hooks.json
  python3 - "$path" <<'PY'
import json, re, sys
path = sys.argv[1]
config = json.load(open(path))
pre = config["hooks"]["preToolUse"]
config["hooks"]["preToolUse"] = [h for h in pre if not re.search(r"rtk-rewrite\.(ps1|sh)", h.get("command", ""))]
with open(path, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")
PY
}

sync_claude_mcp() {
  command -v claude >/dev/null 2>&1 || { echo "warning: claude CLI not on PATH; skipped Claude MCP servers" >&2; return 0; }
  command -v python3 >/dev/null 2>&1 || { echo "warning: python3 not found; skipped Claude MCP servers" >&2; return 0; }
  local name cmd existing
  # Read user-scope names from ~/.claude.json: "claude mcp get" starts each server, which stalls the git hooks.
  existing=" $(python3 - "$home/.claude.json" <<'PY'
import json, os, sys
path = sys.argv[1]
print(" ".join(json.load(open(path)).get("mcpServers", {}) or {}) if os.path.exists(path) else "")
PY
) "
  while IFS=$'\t' read -r name cmd; do
    [[ -n "$cmd" ]] || { echo "warning: MCP $name is not a command server; skipped" >&2; continue; }
    [[ "$existing" == *" $name "* ]] && continue
    note "claude MCP $name added (user scope)"
    $check && continue
    # shellcheck disable=SC2086
    (cd "$home" && eval "claude mcp add -s user \"\$name\" -- $cmd")
  done < <(python3 - "$root/.mcp.json" <<'PY'
import json, shlex, sys
for name, spec in json.load(open(sys.argv[1]))["mcpServers"].items():
    parts = [spec["command"], *spec.get("args", [])] if "command" in spec else []
    print(name + "\t" + " ".join(shlex.quote(p) for p in parts))
PY
)
}

sync_rtk() {
  command -v rtk >/dev/null 2>&1 || { echo "warning: rtk not on PATH; project hooks no-op until it is installed (scripts/setup_rtk.sh)" >&2; return 0; }
  if ! grep -qs "rtk hook claude" "$home/.claude/settings.json"; then
    note "claude RTK hook registered (rtk init -g)"
    $check || rtk init -g --hook-only --auto-patch
  fi
  if ! grep -qs "rtk hook cursor" "$home/.cursor/hooks.json"; then
    note "cursor RTK hook registered (rtk init -g --agent cursor)"
    $check || rtk init -g --agent cursor --hook-only --auto-patch
  fi
}

if ! $check; then
  # Record the clone and keep list first, so a later failed step cannot lose --keep on the next run.
  keep_json="$(for k in $keep; do printf '"%s",' "$k"; done)"
  mkdir -p "$home/.claude"
  printf '{\n  "repo": "%s",\n  "keep": [%s],\n  "installed": "%s"\n}\n' "$root" "${keep_json%,}" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >"$manifest"
fi

sync_skills "$home/.claude/skills" claude
sync_skills "$home/.cursor/skills" cursor
sync_agents "$home/.claude/agents" claude "$home/.claude/skills"
sync_agents "$home/.cursor/agents" cursor "$home/.cursor/skills"
sync_cursor_mcp
remove_legacy_cursor_hook
if [[ "$(cd "$home" && pwd -P)" == "$(cd "$HOME" && pwd -P)" ]]; then
  sync_claude_mcp
  sync_rtk
else
  echo "--user-home is not the current home; skipped claude mcp and rtk init."
fi

if $check; then
  if [[ "$drift" -ne 0 ]]; then
    echo "User install is out of date. Run scripts/install_user.sh"
    exit 1
  fi
  echo "User install is in sync with $root."
  exit 0
fi

[[ -n "$backup_dir" ]] && echo "Backup: $backup_dir"
echo "User install is in sync with $root. Restart Claude Code and Cursor."
