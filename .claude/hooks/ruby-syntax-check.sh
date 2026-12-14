#!/usr/bin/env bash
# PostToolUse hook: syntax-check Ruby files right after Claude edits them.
# Exit 2 sends stderr back to Claude so it can fix the error immediately.
# Skips silently when the edited file is not .rb or Ruby is not installed
# (e.g. when the app is only run through Docker).

input="$(cat)"

# Extract tool_input.file_path without jq/ruby; JSON-escaped backslashes become slashes.
file="$(printf '%s' "$input" \
  | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
  | head -n 1 \
  | sed 's/\\\\/\//g')"

case "$file" in
  *.rb) ;;
  *) exit 0 ;;
esac

[ -f "$file" ] || exit 0
command -v ruby >/dev/null 2>&1 || exit 0

if ! output="$(ruby -c "$file" 2>&1)"; then
  echo "Ruby syntax error in $file:" >&2
  echo "$output" >&2
  exit 2
fi

exit 0
