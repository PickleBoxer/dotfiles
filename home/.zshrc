# Modern Zsh configuration without Oh My Zsh
# Much faster startup time

# Homebrew (must come first: sets PATH/MANPATH/INFOPATH so brew-installed
# tools are found ahead of /usr/bin, and adds both bin/ and sbin/)
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Options
setopt AUTO_CD              # cd by just typing directory name
setopt AUTO_PUSHD           # Make cd push old dir to dirstack
setopt PUSHD_IGNORE_DUPS    # Don't push duplicates
setopt INTERACTIVE_COMMENTS # Allow comments in interactive mode
setopt HIST_IGNORE_DUPS     # Don't record duplicates
setopt HIST_FIND_NO_DUPS    # Don't show duplicates in search
setopt SHARE_HISTORY        # Share history between sessions

# History
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000

# Key bindings (emacs mode)
bindkey -e

# Set numeric keys
bindkey -s "^[Op" "0"
bindkey -s "^[Ol" "."
bindkey -s "^[OM" "^M"
bindkey -s "^[Oq" "1"
bindkey -s "^[Or" "2"
bindkey -s "^[Os" "3"
bindkey -s "^[Ot" "4"
bindkey -s "^[Ou" "5"
bindkey -s "^[Ov" "6"
bindkey -s "^[Ow" "7"
bindkey -s "^[Ox" "8"
bindkey -s "^[Oy" "9"
bindkey -s "^[Ok" "+"
bindkey -s "^[Om" "-"
bindkey -s "^[Oj" "*"
bindkey -s "^[Oo" "/"

# Completions (built-in Zsh)
# Set fpath before compinit and run compinit only once: a second run with a
# different fpath rebuilds the completion cache on every startup.
# Homebrew's site-functions are already added by brew shellenv.
fpath=("$HOME/.local/share/zsh/site-functions" $fpath)
autoload -Uz compinit
# Full security check (compaudit) at most once a day; otherwise trust the dump.
# touch because compinit only rewrites the dump when fpath changes.
_zcompdump_stale=(${ZDOTDIR:-$HOME}/.zcompdump(N.mh+24))
if [[ ! -f ${ZDOTDIR:-$HOME}/.zcompdump || -n $_zcompdump_stale ]]; then
    compinit && touch ${ZDOTDIR:-$HOME}/.zcompdump
else
    compinit -C
fi
unset _zcompdump_stale

# Load dotfiles
for file in ~/.dotfiles/home/.{exports,aliases,functions}; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file"
done

# Load custom dotfiles
for file in ~/.dotfiles-custom/shell/.{exports,aliases,functions,zshrc}; do
    [ -r "$file" ] && [ -f "$file" ] && source "$file"
done
unset file

# NPM
NPM_PACKAGES="${HOME}/.npm-packages"
export MANPATH="${MANPATH-$(manpath)}:$NPM_PACKAGES/share/man"
typeset -U manpath # nested shells would append the npm man dir again

# Xdebug
export XDEBUG_CONFIG="idekey=VSCODE"

# Paths, highest priority first (-U drops duplicates, e.g. in nested shells)
typeset -U path
path=(
    "$HOME/.local/bin"
    "$HOME/bin"
    "$HOME/.config/phpmon/bin"
    /usr/local/bin
    "$HOME/.composer/vendor/bin"
    "$HOME/.dotfiles/bin"
    $path
    "$NPM_PACKAGES/bin"
)

# Modern tools
# Starship prompt
if command -v starship &>/dev/null; then
    # Conductor's terminal can't render Nerd Font glyphs, so use a plain prompt
    # there. Every other terminal (Ghostty, iTerm, ...) uses the main config.
    if [[ "$__CFBundleIdentifier" == "com.conductor.app" || -n "$CONDUCTOR_INTERNAL_BIN_DIR" ]]; then
        export STARSHIP_CONFIG=~/.dotfiles/config/starship-plain.toml
    else
        export STARSHIP_CONFIG=~/.dotfiles/config/starship.toml
    fi
    eval "$(starship init zsh)"
fi

# zoxide - smarter cd
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# fnm - Node.js version manager
if command -v fnm &>/dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# fzf - fuzzy finder
if command -v fzf &>/dev/null; then
    # Ctrl+T: include dotfiles, skip .git and anything gitignored
    if command -v fd &>/dev/null; then
        export FZF_CTRL_T_COMMAND="fd --hidden --exclude .git --strip-cwd-prefix"
    fi
    eval "$(fzf --zsh)"
fi

# direnv - directory-specific env vars
if command -v direnv &>/dev/null; then
    eval "$(direnv hook zsh)"
fi

# zsh-autosuggestions (installed via brew)
if [ -f $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    source $HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# zsh-syntax-highlighting (installed via brew) - must be last
if [ -f $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    source $HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
