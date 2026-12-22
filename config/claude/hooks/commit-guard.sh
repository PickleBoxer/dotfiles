#!/usr/bin/env bash
# PreToolUse hook (Bash): ask before `git commit`, unless the session is in Auto mode.
# Push, merge, rebase and cherry-pick are guarded by permissions.ask in settings.json.

# Matches `git commit`, `git -C dir commit`, `git -c key=value commit` and the commit aliases,
# anywhere in the command. If the input can't be parsed, the raw JSON is checked instead.
input="$(cat)"
[ "$(jq -r '.permission_mode // empty' <<<"$input" 2>/dev/null)" = "auto" ] && exit 0

command="$(jq -r '.tool_input.command // empty' <<<"$input" 2>/dev/null)" || command="$input"
pattern='(^|[^[:alnum:]_.-])(git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit|gcm|gcam|gcad)([^[:alnum:]_-]|$)'

if [[ "$command" =~ $pattern ]]; then
    echo '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Chunk mode: commits need your approval."}}'
fi
exit 0
