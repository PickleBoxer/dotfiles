#!/usr/bin/env bash
# SessionStart hook: tell Claude it can orchestrate through Herdr.
# Prints nothing outside a Herdr terminal, so other sessions get no extra context.

[ -n "$HC_TERMINAL_ID" ] || exit 0

cat <<EOF
You run inside Herdr as hc terminal $HC_TERMINAL_ID. With hc you can:
- start other agents (claude, pi) in background terminals with a name, folder and task; they report back to you with hc send
- read their screens, send follow-ups, interrupt them, wait for one or all to finish, then kill and remove them
- run slow jobs (tests, builds, gh run watch) in a background terminal and wait without blocking
- run commands and read or edit files on other machines (--on <machine>)
With herdr-app you can open spaces, tabs and panes for the user (only when asked) and customize Herdr: layouts, keys, themes, mods.
Before using hc, load the herdr-agents skill; before using herdr-app, load the herdr-app skill.
Start helper agents on your own when work splits into parallel parts.
EOF
