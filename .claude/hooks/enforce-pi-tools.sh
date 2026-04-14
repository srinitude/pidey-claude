#!/bin/bash
set -euo pipefail

input_json="$(cat)"
tool_name="$(printf '%s' "$input_json" | jq -r '.tool_name // empty')"
project_dir="$(node -e 'const path=require("path"); console.log(path.resolve(process.argv[1]).replace(/\\/g, "/"))' "${CLAUDE_PROJECT_DIR:-$PWD}")"

emit_deny() {
  local reason="$1"
  jq -n --arg reason "$reason" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
}

resolve_path() {
  local raw_path="$1"
  if [ -z "$raw_path" ]; then
    return 0
  fi
  node -e '
    const path = require("path");
    const raw = process.argv[1];
    const base = process.argv[2];
    const resolved = path.isAbsolute(raw) ? path.resolve(raw) : path.resolve(base, raw);
    console.log(resolved.replace(/\\/g, "/"));
  ' "$raw_path" "$project_dir"
}

is_protected_path() {
  local target="$1"
  local basename_target
  basename_target="$(basename "$target")"

  case "$target" in
    "$project_dir/CLAUDE.md"|"$project_dir/PI_SYSTEM_PROMPT.md"|"$project_dir/.claude/settings.json"|"$project_dir/.claude/settings.local.json")
      return 0
      ;;
    "$project_dir/.claude/hooks/"*|"$project_dir/.claude/output-styles/"*)
      return 0
      ;;
  esac

  if [ "$basename_target" = "CLAUDE.md" ] && [ "$target" != "$project_dir/CLAUDE.md" ]; then
    return 0
  fi

  if [ "$basename_target" = "CLAUDE.local.md" ]; then
    return 0
  fi

  return 1
}

bash_mentions_protected_target() {
  local command="$1"
  case "$command" in
    *CLAUDE.md*|*CLAUDE.local.md*|*PI_SYSTEM_PROMPT.md*|*.claude/settings.json*|*.claude/settings.local.json*|*.claude/hooks/*|*.claude/output-styles/*)
      return 0
      ;;
  esac
  return 1
}

case "$tool_name" in
  Read)
    exit 0
    ;;
  Edit|Write)
    raw_path="$(printf '%s' "$input_json" | jq -r '.tool_input.file_path // .tool_input.path // empty')"
    resolved_path="$(resolve_path "$raw_path")"
    if [ -n "$resolved_path" ] && is_protected_path "$resolved_path"; then
      emit_deny "Pi-style protection blocks edits to prompt/config surfaces and forbids creating nested CLAUDE.md or any CLAUDE.local.md files."
      exit 0
    fi
    exit 0
    ;;
  Bash)
    command_text="$(printf '%s' "$input_json" | jq -r '.tool_input.command // empty')"
    if bash_mentions_protected_target "$command_text"; then
      emit_deny "Pi-style protection blocks Bash access to prompt/config surfaces because Bash could mutate the system prompt, root CLAUDE.md, settings, hooks, or nested CLAUDE.md files. Use plain task files elsewhere instead."
      exit 0
    fi
    exit 0
    ;;
  *)
    emit_deny "Pi-like profile blocks Claude Code tool $tool_name. Use Bash, Read, Edit, or Write instead."
    exit 0
    ;;
esac
