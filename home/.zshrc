# --- Completions ---------------------------------------------------------
[ -d /opt/homebrew/share/zsh/site-functions ] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
# Full compinit (security check + dump rebuild) at most once a day; otherwise
# trust the cached ~/.zcompdump (-C), which cuts ~0.3s off every new shell.
# Completions for newly installed tools show up within a day (or run
# `rm ~/.zcompdump && exec zsh`).
autoload -Uz compinit
_zcompdump=${ZDOTDIR:-$HOME}/.zcompdump
_zcompdump_stale=($_zcompdump(N.mh+24)) # non-empty when older than 24h
if [[ ! -e $_zcompdump ]] || (( ${#_zcompdump_stale} )); then
  compinit
else
  compinit -C
fi
unset _zcompdump _zcompdump_stale
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # case-insensitive

# --- History --------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_dups hist_ignore_space hist_verify

# --- PATH ------------------------------------------------------------------
export PATH="$HOME/.asdf/shims:$PATH"
export PATH="$HOME/.local/bin:$PATH"  # claude, pi wrapper, user bins
export GOBIN=$HOME/bin
export PATH="$GOBIN:$PATH"

# --- Modular config: ~/.config/zsh/*.zsh -----------------------------------
# tools.zsh (eza/bat/zoxide/fzf/atuin/direnv), sesh.zsh (picker),
# work.zsh (gitignored, machine-local)
for rc in "$HOME/.config/zsh"/*.zsh(N); do
  source "$rc"
done
unset rc

# --- Prompt ---------------------------------------------------------------
command -v starship >/dev/null && eval "$(starship init zsh)"
