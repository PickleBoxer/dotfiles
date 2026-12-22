#!/usr/bin/env bash
# UserPromptSubmit and SessionStart hook: load the work mode rules that match the permission mode.
# Auto = full auto. Every other mode (Manual, Accept edits, ...) = review mode.
# Prints the rules on the first prompt, after a mode switch and after compaction.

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

if [ "$(field hook_event_name)" = "SessionStart" ]; then
    if [ "$(field source)" = "compact" ] && [ -s "$state" ]; then
        show "$(cat "$state")"
    else
        rm -f "$state"   # the next prompt loads the rules
    fi
    exit 0
fi

mode="review"
[ "$(field permission_mode)" = "auto" ] && mode="full-auto"

if [ "$(cat "$state" 2>/dev/null)" != "$mode" ]; then
    echo "$mode" > "$state"
    show "$mode"
fi
exit 0
