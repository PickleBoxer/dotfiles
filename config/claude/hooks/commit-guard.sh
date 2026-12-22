#!/usr/bin/env bash
# PreToolUse hook (Bash): ask before git commands that need my approval.
# Every mode: push, merge, rebase, cherry-pick and commit --amend. permissions.ask in settings.json
# also lists most of these, but its patterns don't cover options before the subcommand (git -C dir push).
# Every mode except Auto: any `git commit`.

# Matches the subcommand after any git options, and the shell aliases, anywhere in the command.
# Text that only mentions a command (such as a commit message) can match too: that asks once more
# than needed. If the input can't be parsed, the raw JSON is checked instead.
input="$(cat)"
mode="$(jq -r '.permission_mode // empty' <<<"$input" 2>/dev/null)"
command="$(jq -r '.tool_input.command // empty' <<<"$input" 2>/dev/null)" || command="$input"

word="([^[:space:]\"']|\"[^\"]*\"|'[^']*')+"
git="git([[:space:]]+-$word([[:space:]]+$word)?)*[[:space:]]+"
start='(^|[^[:alnum:]_.-])'
end='([^[:alnum:]_-]|$)'

ask() {
    echo "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"ask\",\"permissionDecisionReason\":\"$1\"}}"
    exit 0
}

[[ "$command" =~ $start(${git}(push|merge|rebase|cherry-pick)|gpo)$end ]] &&
    ask "Push, merge, rebase and cherry-pick need your approval."
[[ "$command" =~ $start(${git}commit[[:space:]].*--amend|gcad)$end ]] &&
    ask "Amending a commit needs your approval."
[ "$mode" != "auto" ] && [[ "$command" =~ $start(${git}commit|gcm|gcam)$end ]] &&
    ask "Review mode: commits need your approval."
exit 0
