#!/usr/bin/env bash
# UserPromptSubmit and SessionStart hook: load the work mode rules for this session.
# Review is on by default. A prompt that starts with `review:off` or `review:on` switches it.
# on = review.md, off = full-auto.md. The permission mode doesn't matter.
# Prints the rules on the first prompt, after a switch and after compaction.
# commit-guard.sh reads the same state file.

dir="$(cd "$(dirname "$0")/.." && pwd)"
input="$(cat)"
field() { jq -r --arg key "$1" '.[$key] // empty' <<<"$input" 2>/dev/null; }

session="$(field session_id | tr -cd '[:alnum:]_-')"
state_dir="${TMPDIR:-/tmp}/claude-work-mode"
state="$state_dir/${session:-unknown}"
mkdir -p "$state_dir"

show() {
    echo "Active work mode rules. They replace any earlier work mode rules in this session."
    echo
    cat "$dir/$1.md"
}

saved="$(cat "$state" 2>/dev/null)"

if [ "$(field hook_event_name)" = "SessionStart" ]; then
    if [ "$(field source)" = "compact" ] && [ -n "$saved" ]; then
        show "$saved"
    else
        rm -f "$state"   # new, resumed and cleared sessions start with review on
    fi
    exit 0
fi

mode="review"
[ "$saved" = "full-auto" ] && mode="full-auto"

prompt="$(field prompt)"
switch='^[[:space:]]*review:(on|off)([[:space:]]|$)'
if [[ "$prompt" =~ $switch ]]; then
    mode="review"
    [ "${BASH_REMATCH[1]}" = "off" ] && mode="full-auto"
fi

if [ "$saved" != "$mode" ]; then
    echo "$mode" > "$state"
    show "$mode"
fi
exit 0
