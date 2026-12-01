# Disable terminal bell
# setopt NO_BEEP

# Homebrew
export HOMEBREW_TEMP=/private/var/db/homebrew/tmp

# Completion (previously initialized by Oh My Zsh)
autoload -Uz compinit && compinit
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.cache/zsh/zcompcache"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
setopt ALWAYS_TO_END COMPLETE_IN_WORD AUTO_MENU

# History (previously configured by Oh My Zsh)
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=10000
setopt EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_VERIFY INC_APPEND_HISTORY SHARE_HISTORY

export DOTFILES_DIR="${${:-$HOME/.zshrc}:A:h}"
export DOT_AI_ROOT="$HOME/Workspaces/leovanhaaren/dot-ai"
export OBSIDIAN_VAULT="$HOME/Obsidian/Personal"
export PI_BACKGROUND_JOBS=1

# Local config
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
[[ -f ~/.aliases ]] && source ~/.aliases
[[ -f ~/.functions ]] && source ~/.functions

# Login keychain: after a restart, shells under a background server (herdr)
# see it locked, so ask for the password once in the first terminal.
# Set SKIP_KEYCHAIN_UNLOCK=1 to skip, e.g. for scripted terminals.
if [[ $OSTYPE == darwin* && -o interactive && -t 0 && -t 1 && -z ${SKIP_KEYCHAIN_UNLOCK:-} ]] && \
  [[ -x "$DOTFILES_DIR/scripts/keychain-unlock.sh" ]]; then
  # Trap Ctrl-C so a cancelled prompt does not abort the rest of this file.
  () { setopt localoptions localtraps; trap ':' INT; "$DOTFILES_DIR/scripts/keychain-unlock.sh" } || true
fi

# SSH keys
export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
#export SSH_AUTH_SOCK="$HOME/.ssh/proton-pass-ssh-agent.sock"
if [[ -x "$DOTFILES_DIR/scripts/ssh-load-keys.sh" ]] && \
  command -v pass-cli >/dev/null 2>&1 && \
  command -v ssh-add >/dev/null 2>&1; then
  "$DOTFILES_DIR/scripts/ssh-load-keys.sh" --if-empty --quiet </dev/null >/dev/null 2>&1 || true
fi

# Path
export PATH="$HOME/.local/bin:$PATH"

# Bun
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Go
command -v go &>/dev/null && export PATH="$PATH:$(go env GOPATH)/bin"
export GOPRIVATE=github.com/leovanhaaren/*

# Editor
export EDITOR="code --wait"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Home Assistant CLI
command -v hass-cli &>/dev/null && source <(_HASS_CLI_COMPLETE=zsh_source hass-cli)
export HASS_SERVER=pass://Development/hass-cli/HASS_SERVER
export HASS_TOKEN=pass://Development/hass-cli/HASS_TOKEN

# Tmux
[[ -f ~/.tmux.conf ]] && export TMUX_CONF="$HOME/.tmux.conf"

# Taskdown
[[ -x "$(command -v td)" && -f "$HOME/Workspaces/leovanhaaren/taskdown/scripts/td-greeting.sh" ]] && \
  source "$HOME/Workspaces/leovanhaaren/taskdown/scripts/td-greeting.sh"

# Shell integrations
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

[[ -d /opt/homebrew/opt/libpq/bin ]] && export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
[[ -d "$HOME/.opencode/bin" ]] && export PATH="$HOME/.opencode/bin:$PATH"

# Homebrew Zsh plugins
# Syntax highlighting must be loaded after the other Zsh integrations,
# except history-substring-search, which must be loaded after it.
if command -v brew >/dev/null 2>&1; then
  _BREW_PREFIX="${HOMEBREW_PREFIX:-$(brew --prefix)}"
  if [[ -r "$_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    # Fall back to completion candidates when history has no match.
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    source "$_BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
    # Tab accepts a visible suggestion, otherwise runs normal completion.
    _tab_accept_or_complete() {
      if [[ -n $POSTDISPLAY ]]; then
        zle autosuggest-accept
      else
        zle expand-or-complete
      fi
    }
    zle -N _tab_accept_or_complete
    bindkey '^I' _tab_accept_or_complete
  fi
  [[ -r "$_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
    source "$_BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  if [[ -r "$_BREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh" ]]; then
    source "$_BREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down
    bindkey '^[OA' history-substring-search-up
    bindkey '^[OB' history-substring-search-down
  fi
  unset _BREW_PREFIX
fi


# oMLX: CLI shim path begin
case ":$PATH:" in
  *":$HOME/.omlx/bin:"*) ;;
  *) export PATH="$HOME/.omlx/bin:$PATH" ;;
esac
# oMLX: CLI shim path end

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end
