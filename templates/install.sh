#!/usr/bin/env bash
# Install the playbook guards into a project. The OWNER runs this, not the AI.
# Usage:  bash install.sh <project-dir> <module> [module...]
# Modules: infra-ops ai-and-data engineering
# Never overwrites an existing file; it reports it instead.
set -euo pipefail
[ $# -ge 2 ] || { echo "usage: bash install.sh <project-dir> <module> [module...]"; exit 1; }

src="$(cd "$(dirname "$0")" && pwd)"
playbook="$(cd "$src/.." && pwd)"
# Windows: write D:/path, not /d/path, so Claude Code can resolve @imports
command -v cygpath >/dev/null 2>&1 && playbook="$(cygpath -m "$playbook")"
dst="$(cd "$1" && pwd)"; shift

modules=""
for m in "$@"; do
  [ -f "$playbook/modules/$m.md" ] || { echo "unknown module: $m"; exit 1; }
  modules+="- $playbook/modules/$m.md"$'\n'
done

copy() { # relative path
  if [ -e "$dst/$1" ]; then echo "  kept existing: $1 (compare with $src/$1 by hand)"
  else mkdir -p "$(dirname "$dst/$1")"; cp "$src/$1" "$dst/$1"; echo "  installed: $1"; fi
}

echo "Installing playbook guards into $dst"
for f in .claude/settings.json .claude/hooks/guard.sh .claude/prod-hosts.txt .pre-commit-config.yaml CODEOWNERS CLAUDE.md AGENTS.md; do copy "$f"; done
chmod +x "$dst/.claude/hooks/guard.sh" 2>/dev/null || true
[ -e "$dst/PROJECT-BRIEF.md" ] || { cp "$playbook/PROJECT-BRIEF.md" "$dst/PROJECT-BRIEF.md"; echo "  installed: PROJECT-BRIEF.md"; }

# Fill in paths (only in files this run just created from templates)
for f in CLAUDE.md AGENTS.md; do
  if grep -q "PLAYBOOK" "$dst/$f"; then
    tmp="$(mktemp)"
    # Pass values via the environment: macOS (BSD) awk rejects newlines in -v values
    PB="$playbook" MODS="$modules" awk '{ gsub(/PLAYBOOK/, ENVIRON["PB"]); if ($0 == "MODULES") printf "%s", ENVIRON["MODS"]; else print }' "$dst/$f" > "$tmp" && mv "$tmp" "$dst/$f"
  fi
done

cat <<MSG

Done. Three things only YOU can do:
  1. Put your production hostnames/IPs in .claude/prod-hosts.txt
  2. Replace @OWNER in CODEOWNERS with your GitLab username
  3. Start Claude Code in the project and type /permissions to confirm the deny list is active
Then send the Session 0 message from the playbook README.
MSG
