# My dotfiles

![Terminal](images/terminal.jpeg)

[![skills.sh](https://skills.sh/b/PickleBoxer/dotfiles)](https://skills.sh/PickleBoxer/dotfiles)
![macOS](https://img.shields.io/badge/macOS-only-black?logo=apple)
![Shell](https://img.shields.io/badge/shell-zsh%20%2B%20starship-blue)
![Forked from](https://img.shields.io/badge/fork-freekmurze%2Fdotfiles-lightgrey)

macOS dotfiles for Laravel/PHP work: fast Rust CLI tools, a Starship prompt, and one shared AI setup for **Claude Code** and **Codex**.

**[Install](#install)** · **[Shell](#shell)** · **[Daily use](#daily-use)** · **[Dev stack](#dev-stack)** · **[AI setup](#ai-setup)** · **[Customize](#customize)** · **[Maintain](#maintain)**

---

## Install

```bash
# 1. SSH keys (skips keys that exist): work id_ed25519 and personal id_ed25519_personal, both in the keychain
curl -fsSL https://raw.githubusercontent.com/PickleBoxer/dotfiles/main/ssh.sh | sh -s work@email.com personal@email.com

# 2. Clone and install (idempotent, safe to re-run)
git clone git@github.com:PickleBoxer/dotfiles.git ~/.dotfiles
GIT_SSH_COMMAND="ssh -i ~/.ssh/id_ed25519_personal -o IdentitiesOnly=yes" \
  git clone git@github.com:PickleBoxer/dotfiles-custom.git ~/.dotfiles-custom   # private, optional
cd ~/.dotfiles && bin/install
```

> [!TIP]
> Clone `dotfiles-custom` **before** `bin/install` so private skills and shell settings link on the first run. Later works too: the sync job picks it up within a minute. It needs the personal key because `~/.ssh/config` doesn't exist yet.

AI setup only, without the rest:

```bash
curl -fsSL https://raw.githubusercontent.com/PickleBoxer/dotfiles/main/bin/install-claude-code | bash
```

### New Mac checklist

Not in dotfiles, so do these by hand:

1. **SSH keys.** Copy `~/.ssh/id_ed25519*` from the old Mac, or let `ssh.sh` make new ones. Add each public key to its GitHub account twice, as an Authentication key and as a Signing key: work to `maticvertacnik`, personal to `PickleBoxer`.
2. **gh logins.** `gh auth login` once per account, then `gh auth switch --user maticvertacnik` so work is active.
3. **Personal repos.** Clone into `~/dev/code/personal/`: `git clone git@github.com:PickleBoxer/<repo>.git`.
4. **Chrome theme.** `chrome://extensions` → Developer mode → Load unpacked → `~/.dotfiles/config/chrome-theme`.
5. **Local-only work folders.** The workspace root in `~/dev/code` has no git remote on purpose, so copy the whole folder from the old Mac. That also brings its `AGENTS.md`, skills and `.scratch/`.
6. **Claude Code.** Run `claude` and log in. Plugins from `settings.json` download in the background; then check the Errors tab in `/plugin` and install any that are missing with `claude plugin install <name>@<marketplace>`.
7. **Claude Code per project.** Copy the gitignored `.claude/settings.local.json` files you still want. Add project MCP servers again with `claude mcp add`; `claude mcp list` in the project on the old Mac shows them. Don't copy `~/.claude.json`: it also holds machine state.
8. **Check.** In a personal repo, `git config user.email` shows the personal email and `gh api user -q .login` shows `PickleBoxer`. Elsewhere you get the work ones.
9. **Xcode.** `mas install 497799835` (sign in to the App Store first), then `sudo xcode-select -s /Applications/Xcode.app` and `sudo xcodebuild -license accept`. Needed by `xcode-build-server`.
10. Optional: `mackup restore` for app settings (TablePlus, Stats). `bin/update` backs them up to iCloud; the list is in `macos/.mackup.cfg`.
11. Optional: copy `~/.claude/projects` to keep old Claude Code chats.

## Git accounts

The folder picks the GitHub account, so repos need no setup of their own:

| | Work (default) | Personal (`~/dev/code/personal/`) |
|---|---|---|
| Commit email and signing key | `home/.gitconfig`, `id_ed25519` | `home/.gitconfig-personal`, `id_ed25519_personal` |
| SSH | `github.com` → work key | `git@github.com:` rewritten to the `github-PickleBoxer.com` alias → personal key |
| `gh` and HTTPS git | `GH_TOKEN` from `config/direnv/work.envrc` (`~/dev/code/.envrc`) | `GH_TOKEN` from `config/direnv/personal.envrc` (nearer, so it wins), also linked to `~/.dotfiles/.envrc` |

A repo with a PickleBoxer remote gets the personal identity anywhere, `~/.dotfiles` included. Don't set `user.email` in a repo: it overrides the folder.

The `GH_TOKEN` part needs direnv. Ghostty, Herdr and VS Code terminals load it in the shell, Claude Code through a `SessionStart` hook (`config/claude/hooks/direnv-env.sh`), and the Tasks panel in Herdr runs `gh` through it. Other agents that Herdr starts directly, other mods and GUI apps use the active `gh` account, so keep `maticvertacnik` active. A repo with its own `.envrc` needs `source_up` at the top to keep the folder account. Git identity, signing and SSH come from git config and work in every app.

---

## Shell

| Tool                            | Replaces        | Why                                           |
| ------------------------------- | --------------- | --------------------------------------------- |
| [Starship](https://starship.rs) | Oh My Zsh       | Fast minimal prompt, `config/starship.toml`   |
| zoxide                          | z.sh / autojump | Frecency jumping, Rust speed                  |
| fzf                             |                 | Fuzzy files, history, dirs                    |
| direnv                          |                 | Per-directory env vars                        |
| fnm                             | nvm             | ~40x faster Node switching                    |
| bat                             | cat             | Syntax highlighting, git integration          |
| eza                             | ls              | Icons, tree view, git status                  |
| ripgrep (`rg`)                  | grep            | 5-10x faster, respects `.gitignore`           |
| fd                              | find            | Simpler syntax, ~10x faster                   |
| git-delta                       | diff            | Side-by-side, highlighted diffs               |
| jq                              |                 | JSON processing                               |

Nerd Fonts install via the Brewfile. QuickLook plugins preview code, markdown, JSON, CSV, patches, and archives in Finder.

<details>
<summary><b>Prompt git symbols</b></summary>

| Symbol  | Meaning        |
| :-----: | -------------- |
|   `!`   | Modified       |
|   `+`   | Staged         |
|   `?`   | Untracked      |
|   `✘`   | Deleted        |
|   `=`   | Conflicted     |
|   `$`   | Stashed        |
| `⇡` `⇣` | Ahead / behind |

The green `➜` becomes a red `❯` after a non-zero exit code. Needs a Nerd Font for the branch icon.

</details>

<details>
<summary><b>Conductor terminal fallback</b></summary>

Conductor's terminal can't render Nerd Font glyphs. `.zshrc` and `.aliases` detect it (`$__CFBundleIdentifier` / `$CONDUCTOR_INTERNAL_BIN_DIR`) and switch automatically:

| Terminal            | Starship config              | `eza` icons |
| ------------------- | ---------------------------- | :---------: |
| Ghostty, iTerm, ... | `config/starship.toml`       |      ✓      |
| Conductor           | `config/starship-plain.toml` |      ✗      |

</details>

---

## Daily use

| Keys / command               | Does                                        |
| ---------------------------- | ------------------------------------------- |
| `z <dir>` · `zi`             | Jump to a frequent dir · interactive picker |
| <kbd>Ctrl</kbd>+<kbd>R</kbd> | Fuzzy history                               |
| <kbd>Ctrl</kbd>+<kbd>T</kbd> | Fuzzy file (skips gitignored files)         |
| <kbd>Alt</kbd>+<kbd>C</kbd>  | Fuzzy `cd` (left Option in Ghostty)         |
| `a` · `c` · `p`              | `php artisan` · `claude` · Pest/PHPUnit     |
| `ask` · `ask "question"`     | Claude Code in `~/dev/chat`, outside repos  |
| `..` · `...` · `....`        | Up one, two or three directories            |
| `ll` · `lt` · `lta`          | Long list · tree · tree with hidden files   |
| `g` · `d`                    | `git` · `docker`                            |
| `gcm` · `gcam` · `gcad`      | Commit · commit all tracked · amend all     |
| `mfs`                        | `php artisan migrate:fresh --seed`          |
| `nah`                        | `git reset --hard; git clean -df`           |
| `bin/update`                 | Update dotfiles and tools, back up settings |

<details>
<summary><b>jq examples</b></summary>

```bash
curl api.github.com/users/PickleBoxer | jq
cat composer.json | jq '.require'
php artisan tinker --execute="echo json_encode(User::first());" | jq
```

</details>

---

## Dev stack

|                | Via      | Notes                                                                                       |
| -------------- | -------- | ------------------------------------------------------------------------------------------- |
| PHP + Composer | Homebrew | `bin/update`, then pick the version in PHP Monitor                                          |
| Node.js        | fnm      | `fnm install --lts`, `fnm use 20`, `fnm list`                                               |
| **DDEV**       | Homebrew | Primary. Docker, per-project PHP, DB, services                                              |
| Laravel Valet  | Composer | Optional, lighter, one global PHP. `composer global require laravel/valet && valet install` |

Both can coexist. Prefer DDEV when a project needs a specific PHP version or services (MySQL, Redis, ...).

### DDEV commit signing

`bin/install` links `~/.gitconfig` and `~/.ssh/id_ed25519.pub` into `~/.ddev/homeadditions/` and adds the key to the host agent, so every container signs commits with your identity.

> [!IMPORTANT]
> After each reboot run `ddev auth ssh` to forward the agent into containers.

Custom SSH hosts inside containers (e.g. self-hosted GitLab): `~/.ddev/homeadditions/.ssh/config.d/custom.conf`.

### Packages

Everything lives in [`config/Brewfile`](config/Brewfile). Add a tool:

```bash
echo 'brew "tree"' >> ~/.dotfiles/config/Brewfile && brew bundle --file=~/.dotfiles/config/Brewfile
```

<details>
<summary><b>Full package list</b></summary>

| Group                        | Packages                                                                                                                                               |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Core                         | node, bun, git, gh, pkgconf, 1password-cli, git-secret, imagemagick, ghostscript, yarn, mackup, mole, subversion, mkcert, cloudflared, ngrok           |
| Local dev                    | ddev, phpmon, php, php@8.5, php@8.4, composer, libmemcached                                                                                            |
| Apps                         | ghostty, herdr-app, claude, google-chrome, slack, tableplus, visual-studio-code, docker-desktop, postman, imageoptim, stats, xcode-build-server                |
| Modern CLI                   | starship, zoxide, bat, eza, ripgrep, fd, git-delta, fnm, fzf, direnv, jq, mas, tree, uv, coreutils, grep, gnu-sed, bash                                |
| Zsh                          | zsh-autosuggestions, zsh-syntax-highlighting                                                                                                           |
| Fonts                        | font-jetbrains-mono(-nerd-font), font-open-sans, font-roboto, font-bitter, font-lato                                                                   |
| QuickLook                    | qlmarkdown, betterzip, suspicious-package                                                                                                              |
| PHP extensions _(prompted)_  | imagick, memcached, xdebug, redis                                                                                                                      |
| Global Composer _(prompted)_ | laravel/pint, laravel/envoy, laravel/installer, spatie/phpunit-watcher                                                                                 |

</details>

---

## AI setup

One source in `config/claude/`, read by both Claude Code and Codex. Nothing is duplicated per tool.

```
config/claude/
├── CLAUDE.md       instructions, linked into both harnesses
├── settings.json   Claude Code settings, permissions, hooks
├── rules/          always-loaded rules (working style, commit conventions)
├── review.md       rules while review is on (default)
├── full-auto.md    rules while review is off
├── agents/         custom subagents
├── hooks/          hook scripts, called by path from settings.json
└── skills/         5 skills
```

`CLAUDE.md` imports the format of the task folders (`.agents/tasks/`) from [pickle](https://github.com/PickleBoxer/pickle): `skills/planning-and-task-breakdown/references/task-files.md`. `bin/install` clones it to `~/dev/code/personal/pickle` when it is missing. The import reads the clone, so pull it to update. Codex doesn't expand the import and is told to read the file.

### Skills

| Area             | Skills                                                                                |
| ---------------- | ------------------------------------------------------------------------------------- |
| Laravel / PHP    | `laravel-inertia-react-structure` · `speeding-up-laravel-tests`                       |
| Tools            | `code-snippet-images` · `herdr-agents` · `herdr-app`                                  |

<details>
<summary><b>What each skill does</b></summary>

- `laravel-inertia-react-structure`: frontend structure for Inertia + React
- `speeding-up-laravel-tests`: diagnose slow Pest suites
- `code-snippet-images`: code screenshots for social and docs
- `herdr-agents`: run helper agents and slow jobs in Herdr terminals with `hc`, inside or outside Herdr
- `herdr-app`: drive the Herdr window and customize its layouts, keys, themes and mods

</details>

**Adding one:** `npx skills add <owner/repo>`, then commit `config/claude/skills/`. Browse at [skills.sh](https://skills.sh).

> [!TIP]
> The **name and description** decide whether a skill ever triggers, so write them around the phrases you'd type. Keep the body short and push detail into `references/`, which loads only on demand.

### Work modes

Claude works in vertical slices, and each slice is one commit. The review switch sets what happens when a slice is done. Start a prompt with the switch, alone or followed by a task:

| Switch | After each slice | Commits |
| --- | --- | --- |
| `review:on` (default) | Stops and waits for "next" | You commit; Claude gives the message |
| `review:off` | Starts the next one | Claude commits, on a branch |

The switch lasts for the session. New, resumed and cleared sessions start with review on. The permission mode is separate and defaults to Auto: no prompts, risky actions are checked.

`hooks/work-mode.sh` loads `review.md` or `full-auto.md`, and `hooks/commit-guard.sh` asks before `git commit` while review is on. Push, merge, rebase, cherry-pick and amend always ask.

Each slice runs only its own tests. After the last one, a final check covers everything affected, not the full suite.

Full auto works best with a goal, a way to check the result ("done when ..."), what must not change and, if you like, a time target.

### When a new model arrives

Instructions written for an older model can hold a newer one back, so review them at every release:

1. Update Claude Code, switch to the new model and run `/doctor prompt-audit`.
2. Paste this with a link to the model's release guide:

   > Read this guide thoroughly, review my existing CLAUDE.md and skills, identify outdated or redundant instructions, and optimize them for the new model while preserving my personal preferences and project-specific requirements. Show me what you'd change and why before applying anything.

### Agents

```mermaid
flowchart TD
    M["Main session<br/>Opus, medium effort<br/>plan, edits, tests, answer"]
    M -->|delegates by description| R["researcher<br/>Haiku, read-only + web<br/>WebFetch, WebSearch"]
    R -.->|sourced findings| M
```

- `researcher` handles docs, changelogs, and web lookups
- Pass `model: "opus"` per call when a search needs judgment
- PHP simplification comes from `laravel-simplifier` (`laravel@laravel` plugin), not a local agent

### Herdr orchestration

Inside Herdr, a `SessionStart` hook (`hooks/herdr-context.sh`) tells Claude its `hc` terminal address and which skill to load. Outside Herdr it prints nothing. A `PostToolUse` hook (`agent-tasks/hooks/herdr-task.sh` in the herdr-mods clone) labels the terminal with the task whose `todo.md` was just changed, so the Tasks panel shows the agent on the right task. `herdr-agents` covers `hc` (helper agents, slow jobs, remote machines) and `herdr-app` covers the window and Herdr's config. Both point to the manuals the binaries ship (`hc --skill`, `herdr-app --skill`), so the manuals stay current with Herdr updates. Claude may start helper agents on its own when work splits into parallel parts. Start them in folders Claude already trusts, or they stop at the trust dialog.

The `tasks` layout is Herdr's `main` plus the Tasks, Linear and PRs panels, all in the mod `agent-tasks`. The Tasks panel shows the agents' tasks (`.agents/tasks/`) in the shown repo, from all its worktrees. `agent-tabs` is a clone of Herdr's `sheet-tabs` with the Tasks, Linear and PRs buttons and a settings gear, so Herdr updates don't reach it. Switch layouts with ⌘⇧L. All three live in [herdr-mods](https://github.com/PickleBoxer/herdr-mods): `bin/install` clones it to `~/dev/code/personal/herdr-mods` when it is missing and links them from there.

### Code intelligence

| Server                   | Files        | Gives                         | Install                                          |
| ------------------------ | ------------ | ----------------------------- | ------------------------------------------------ |
| `php-lsp` (Intelephense) | `.php`       | Types, references, signatures | `npm i -g intelephense`                          |
| `typescript-lsp`         | `.ts` `.tsx` | TS intelligence               | `npm i -g typescript-language-server typescript` |

<details>
<summary><b>Settings, plugins, and per-project scoping</b></summary>

`config/claude/settings.json` → `~/.claude/settings.json`, shared by every project.

| Key                                                         | Purpose                                                                                                               |
| ----------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `permissions`                                               | `allow` / `deny` / `ask` lists, `defaultMode: acceptEdits`. Asks before e.g. `git push` or reading `~/.ssh` or `.env` |
| `enabledPlugins`                                            | Toggle whole plugins (`php-lsp`, `typescript-lsp`, `pickle`, ...)                                                     |
| `skillOverrides`                                            | Per loose skill: `on` · `name-only` · `user-invocable-only` · `off`                                                   |
| `autoMode`                                                  | Machine-specific context for auto mode. Don't copy between repos                                                      |
| `effortLevel` `fastMode` `spinnerVerbs` `cleanupPeriodDays` | Misc tuning                                                                                                           |

**Scoping.** Both keys work in any settings file, and list entries merge:

| Scope              | File                                 |
| ------------------ | ------------------------------------ |
| User, all projects | `~/.claude/settings.json`            |
| Project, committed | `<repo>/.claude/settings.json`       |
| Project, just you  | `<repo>/.claude/settings.local.json` |

```json
// <repo>/.claude/settings.json
{
  "skillOverrides": { "code-snippet-images": "off" },
  "enabledPlugins": {
    "swift-architecture-skill@swift-architecture-skill": true
  }
}
```

The Swift plugins (`swift-architecture-skill`, `swift-concurrency-agent-skill`, `swiftui-agent-skill`, `swift-testing-agent-skill`) use exactly this: off globally, on per repo.

> [!WARNING]
> `skillOverrides` only affects loose skills. Plugin skills are toggled with `enabledPlugins`.

</details>

<details>
<summary><b>Sharing with Codex</b></summary>

|              | Claude Code                    | Codex                                     |
| ------------ | ------------------------------ | ----------------------------------------- |
| Instructions | `~/.claude/CLAUDE.md`          | `~/.codex/AGENTS.md`                      |
| Skills       | `~/.claude/skills` (whole dir) | `~/.agents/skills/*` (one link per skill) |
| Invoke       | `/code-snippet-images`         | `$code-snippet-images`                    |

`bin/install-agent-skill-sync` installs a LaunchAgent (`dev.maticvertacnik.agent-skill-sync`) that runs at login, watches the skills dir, and rechecks every 60s. It links every dir with a top-level `SKILL.md`, cleans up removed ones, backs up conflicting installs to `~/.agents/backups/link-agent-skills.*`, and leaves unrelated skills alone. `bin/install-claude-code` sets it up on new machines.

- Run now: `bin/link-agent-skills`
- Logs: `~/Library/Logs/dev.maticvertacnik.agent-skill-sync.log`
- Skill missing in Codex? Restart it.

</details>

---

## Customize

| What                                          | Where                                              |
| --------------------------------------------- | -------------------------------------------------- |
| Private aliases, functions, exports, `.zshrc` | `~/.dotfiles-custom/shell/` (auto-loaded)          |
| Private skills                                | `~/.dotfiles-custom/claude/skills/<name>/SKILL.md` |
| Per-project env vars                          | `.envrc` + `direnv allow`                          |

<details>
<summary><b>How private skills work</b></summary>

`bin/link-private-skills` symlinks each one into `config/claude/skills/` and adds it to `.git/info/exclude`, so both harnesses load it while git never sees it. The exclude file is local, so names stay private and nothing conflicts with upstream. It runs first in `bin/link-agent-skills`, so the sync job keeps it current. A private skill never replaces a tracked one with the same name.

```bash
mkdir -p ~/.dotfiles-custom/claude/skills/my-skill
vim ~/.dotfiles-custom/claude/skills/my-skill/SKILL.md
~/.dotfiles/bin/link-private-skills   # or wait up to a minute
```

</details>

---

## Maintain

<details>
<summary><b>What gets symlinked</b></summary>

| `~/`                                                    | → `~/.dotfiles/`                        |
| ------------------------------------------------------- | --------------------------------------- |
| `.zshrc` · `.gitconfig` · `.global-gitignore`           | `home/`                                 |
| `.mackup.cfg`                                           | `macos/`                                |
| `.claude/{skills,agents,rules,settings.json}`           | `config/claude/`                        |
| `.claude/CLAUDE.md` · `.codex/AGENTS.md`                | `config/claude/CLAUDE.md`               |
| `.agents/skills/*`                                      | `config/claude/skills/*`                |
| `.config/ghostty/{config,themes}`                       | `config/ghostty/`                       |
| `.config/herdr-app/{settings,themes/dark-2026}.json`    | `config/herdr/`                         |
| `.config/herdr-app/AGENTS.local.md`                     | `config/herdr/AGENTS.local.md`          |
| `.config/herdr-core/config.toml`                        | `config/herdr/core.toml`                |
| `bin/php-format`                                        | `bin/php-format`                        |
| `.ddev/homeadditions/{.gitconfig,.ssh/id_ed25519.pub}`  | `~/.gitconfig`, `~/.ssh/id_ed25519.pub` |

Linked from `~/dev/code/personal/herdr-mods` instead: `.config/herdr-app/mods/{agent-tasks,agent-tabs}` and `.config/herdr-app/layouts/tasks.json`.

Sourced by `.zshrc`, not linked: `home/.aliases`, `home/.functions`, `home/.exports`.

</details>

<details>
<summary><b>Scripts in <code>bin/</code></b></summary>

| Script                     | Does                                                                                                             |
| -------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `install`                  | Full setup, idempotent                                                                                           |
| `install-claude-code`      | AI setup only: CLI, symlinks, Codex links                                                                        |
| `update`                   | Update dotfiles, Homebrew, npm, Composer                                                                         |
| `update-reminder`          | Notification with the number of outdated packages. `--install` schedules it for the 1st of every month           |
| `doctor`                   | Health check                                                                                                     |
| `link-agent-skills`        | Link skills and the shared instructions into Codex                                                               |
| `link-private-skills`      | Link private skills, excluded from git                                                                           |
| `install-agent-skill-sync` | Background job keeping skill links current                                                                       |
| `conductor-merge`          | Fast-forward the Conductor workspace branch into `main`. `--push` also pushes, clearing Conductor's Changes view |
| `exclude-from-spotlight`   | Add `config/spotlight-exclusions` to Spotlight Search Privacy. Also `list`, `add <dir>`, `remove <dir>`          |

</details>

<details>
<summary><b>Spotlight exclusions</b></summary>

Folders in [`config/spotlight-exclusions`](config/spotlight-exclusions) stay out of Spotlight (`~/dev`, VS Code data, the pnpm store, `/Library/Developer`). It edits the same list as System Settings > Spotlight > Search Privacy.

| To                       | Run                                                                                   |
| ------------------------ | ------------------------------------------------------------------------------------- |
| Add a folder for good    | Add a line to the config, then `exclude-from-spotlight`                               |
| Add on this Mac only     | `exclude-from-spotlight add <dir>`                                                    |
| Remove a folder          | `exclude-from-spotlight remove <dir>`, and delete its line from the config if present |
| See what's excluded      | `exclude-from-spotlight list`                                                         |

Deleting a line alone does nothing: the script only adds, so it never undoes exclusions made in System Settings. Hidden folders, `~/Library/Caches` and temp folders are already skipped by Spotlight. The `.metadata_never_index` marker file no longer works.

</details>

<details>
<summary><b>Syncing from upstream (freekmurze/dotfiles)</b></summary>

`main` merges `upstream/main`, so merge commits record which upstream commits are handled.

**One-time setup**

```bash
git remote add upstream git@github.com:freekmurze/dotfiles.git
git remote set-url --push upstream no_push   # never push upstream
git config rerere.enabled true               # remember resolutions
git config merge.conflictStyle zdiff3        # show common ancestor
```

**Each sync**

```bash
git fetch upstream && git log --oneline main..upstream/main   # empty = up to date
git switch -c sync/upstream main && git merge upstream/main   # resolve, reload shell, test
git switch main && git merge --ff-only sync/upstream && git branch -d sync/upstream && git push origin main
```

**Skip an unwanted commit:** merge up to the one before it, then mark it handled:

```bash
git merge <hash-before-unwanted>
git merge -s ours <unwanted-hash> -m "chore(upstream): skip <reason>"
```

Or merge everything and `git revert` what you don't want.

| Query                                               | Shows                   |
| --------------------------------------------------- | ----------------------- |
| `git log --oneline main..upstream/main`             | Upstream not merged yet |
| `git log --oneline --no-merges upstream/main..main` | Your customizations     |
| `git log --oneline --first-parent main`             | One line per sync       |

> [!TIP]
> Keep personal changes in files upstream never touches (see [Customize](#customize)) to keep conflicts rare.

</details>

---

Created by [Freek Van der Herten](https://github.com/freekmurze), used by many at [Spatie](https://spatie.be).
