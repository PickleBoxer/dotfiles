---
name: herdr-app
description: Drive and customize the Herdr desktop app with herdr-app. Use when the user asks to open, name, split or focus Herdr spaces, tabs or panes, to start an agent in a new space or tab they will work in, to change Herdr layouts, key bindings, themes or settings, to build or fix a Herdr mod (a panel, popup or palette action), to look into Herdr errors, or to check or install Herdr updates. Not for background helper agents or slow jobs (use herdr-agents).
---

# Herdr app

`herdr-app` controls the Herdr window and its config. Agents and programs run in herdr-core (`hc`); the `herdr-agents` skill covers those.

The app carries the current manuals. Read them before acting; don't work from memory:

```sh
herdr-app --skill   # driving the window, customizing, safety
herdr-app commands  # every command with its arguments
```

To customize, also read `~/.config/herdr-app/AGENTS.md` (the app rewrites it on start) and `~/.config/herdr-app/AGENTS.local.md` (the user's own notes and rules), plus the `.d.ts` files beside them when writing mods.

If `herdr-app` is not on PATH, use `~/.local/bin/herdr-app`. Most commands need the window open.

## Rules

- Inspect with `herdr-app ls` and `herdr-app status` before acting, and use IDs from them.
- Change what the user sees (new spaces, tabs, focus) only when asked. Use `--focus false` for things they will look at later.
- Edit config files in place. `settings.json`, `themes/dark-2026.json` and `AGENTS.local.md` are symlinks into `~/.dotfiles/config/herdr/`; don't replace them with regular files. Follow `AGENTS.local.md` when a new file should move into the dotfiles.
- Clone shipped layouts and mods (`layout.clone`, `mod.clone`) before changing them.
- A theme color change also goes into Ghostty (`config/ghostty/themes/dark-2026`) and Chrome (`config/chrome-theme`).
- After a mod or layout change, run `herdr-app check <mod folder>` and `herdr-app status`, and look at `herdr-app shot /tmp/herdr.png` to confirm the result.
- Don't stop, restart or signal the user's app or core. Ask before installing an update.
- `herdr-app feedback` only drafts a report; the user sends it.
