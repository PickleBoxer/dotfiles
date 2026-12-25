# My Herdr setup

Notes for agents working in this folder. The source of truth is my dotfiles repo
(`~/.dotfiles`), and `bin/install` symlinks these files into place:

| Here                                   | In `~/.dotfiles`                       |
| -------------------------------------- | -------------------------------------- |
| `settings.json`                        | `config/herdr/settings.json`           |
| `themes/dark-2026.json`                | `config/herdr/themes/dark-2026.json`   |
| `AGENTS.local.md` (this file)          | `config/herdr/AGENTS.local.md`         |
| `~/.config/herdr-core/config.toml`     | `config/herdr/core.toml`               |

`layouts/tasks.json` and `mods/{agent-tasks,agent-tabs}` are symlinks into their
own public repo, `~/dev/code/personal/herdr-mods` (PickleBoxer/herdr-mods).
`agent-tasks` is one mod with several views: Tasks, Linear, PRs, settings and status.

## Rules

- Edit the files above in place. They are symlinks, so the change lands in the
  dotfiles repo, or in herdr-mods for its layout and mods. Don't replace a
  symlink with a regular file.
- New mods and layouts of mine go into herdr-mods, one folder each, with an `ln`
  line in `bin/install`. Keep private names out: the repo is public.
- `keys.json` and the other `layouts/` and `mods/` are Herdr's shipped defaults
  and are not in the dotfiles. When you change one of them, copy it to `config/herdr/`,
  symlink it back, add the `ln -sf` line to `bin/install` and the row to the
  "What gets symlinked" table in the dotfiles README.
- To change a shipped layout or mod, clone it under a new name first (see
  AGENTS.md), so Herdr updates don't overwrite the change.
- Herdr doesn't reload a symlinked mod when a file in it changes. Recreate the
  link to reload it: `ln -sfn
  ~/dev/code/personal/herdr-mods/<folder>/mods/<name>
  ~/.config/herdr-app/mods/<name>`.
- Don't commit. I review and commit dotfiles and herdr-mods changes myself.

## Look

- Theme `dark-2026` is shared with Ghostty (`config/ghostty/themes/dark-2026`)
  and Chrome (`config/chrome-theme`). Change a color in all three, not just here.
- Font: JetBrainsMono Nerd Font, also used by Ghostty and VS Code. Starship and
  eza need its Nerd Font glyphs.
- Left Option acts as Alt, so fzf's Alt+C works.

## Shell

- Terminals run `zsh -l` (`core.toml`), which loads `~/.zshrc`: Starship, zoxide,
  fnm, fzf and direnv.
- direnv sets `GH_TOKEN` per folder (work account under `~/dev/code`, personal
  under `~/dev/code/personal`). Mods don't get it from the shell: run `gh`
  through `direnv exec .`, as `agent-tasks` does. Otherwise they use the active
  `gh` account, which must stay `maticvertacnik`.
