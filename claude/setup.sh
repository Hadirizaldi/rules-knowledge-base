#!/usr/bin/env bash
# Link ~/.claude to this vault so Claude Code config has a single source of truth.
# Works on Linux, macOS, and Windows (Git Bash). Safe to re-run (idempotent).
# Usage: bash ~/rules-knowledge-base/claude/setup.sh
set -euo pipefail

VAULT="$HOME/rules-knowledge-base"
CLAUDE_DIR="$HOME/.claude"
STAMP="$(date +%Y%m%d-%H%M%S)"

is_windows() {
  case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) return 0 ;; *) return 1 ;; esac
}

fail() { echo "ERROR: $*" >&2; exit 1; }

# Remove an existing link, or move a real file/dir aside as a timestamped backup.
clear_target() {
  local target="$1"
  if [ -L "$target" ]; then
    if is_windows; then
      MSYS_NO_PATHCONV=1 cmd /c rmdir "$(cygpath -w "$target")" >/dev/null
    else
      rm "$target"
    fi
  elif [ -e "$target" ]; then
    mv "$target" "$target.bak-$STAMP"
    echo "  backup: $target.bak-$STAMP"
  fi
}

# Directory link: junction on Windows (no admin needed), symlink elsewhere.
link_dir() {
  local source="$1" target="$2"
  [ -d "$source" ] || fail "missing source directory: $source"
  clear_target "$target"
  if is_windows; then
    MSYS_NO_PATHCONV=1 cmd /c mklink /J "$(cygpath -w "$target")" "$(cygpath -w "$source")" >/dev/null
  else
    ln -s "$source" "$target"
  fi
  echo "  linked: $target -> $source"
}

write_claude_md_stub() {
  local target="$CLAUDE_DIR/CLAUDE.md"
  local stub="@~/rules-knowledge-base/claude/CLAUDE.md"
  if [ -f "$target" ] && [ ! -L "$target" ] && [ "$(cat "$target")" = "$stub" ]; then
    echo "  CLAUDE.md already points to vault"
    return
  fi
  clear_target "$target"
  printf '%s\n' "$stub" > "$target"
  echo "  CLAUDE.md -> $stub"
}

# ~/.claude/rules is a real folder holding one link per rule source (path-scoped rules).
link_rules() {
  local target="$CLAUDE_DIR/rules"
  [ -L "$target" ] && clear_target "$target"  # old layout: rules was a single link
  mkdir -p "$target"
  link_dir "$VAULT/technical/path-scoped" "$target/general"
  link_dir "$VAULT/languages/csharp" "$target/csharp"
}

copy_settings_template() {
  local target="$CLAUDE_DIR/settings.json"
  if [ -e "$target" ]; then
    echo "  settings.json exists, left untouched"
    return
  fi
  cp "$VAULT/claude/settings.example.json" "$target"
  echo "  settings.json created from template -> fill in ANTHROPIC_AUTH_TOKEN"
}

main() {
  [ -d "$VAULT" ] || fail "vault not found at $VAULT (clone it there first)"
  mkdir -p "$CLAUDE_DIR"

  echo "Setting up $CLAUDE_DIR from $VAULT"
  write_claude_md_stub
  link_rules
  link_dir "$VAULT/claude/agents" "$CLAUDE_DIR/agents"
  link_dir "$VAULT/claude/skills" "$CLAUDE_DIR/skills"
  copy_settings_template
  echo "Done. Start a new Claude Code session to load the config."
}

main "$@"
