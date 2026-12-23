#!/usr/bin/env bash
# SessionStart hook: load the folder's direnv variables, such as GH_TOKEN, before each shell command Claude runs.
# An agent that Herdr or an app starts directly never gets them from the shell's direnv hook.
# Saves only the direnv command, so no token is written to disk.

[ -n "$CLAUDE_ENV_FILE" ] && command -v direnv >/dev/null || exit 0

echo 'eval "$(direnv export bash 2>/dev/null)"' >>"$CLAUDE_ENV_FILE"
