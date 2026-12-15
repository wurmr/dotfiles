# Kept as close to fish/config.fish as zsh allows, for machines without fish.

# PATH first, so the tool checks below can find what's installed there.
# typeset -U drops duplicates (nested shells); (N/) skips missing directories.
typeset -U path
path=(~/.cargo/bin(N/) ~/.local/bin(N/) ~/.fzf/bin(N/) $path)
[ -f /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

if (( $+commands[nvim] )); then
  export EDITOR=nvim
  export VISUAL=nvim
fi

# Fish-like shell behaviour
setopt AUTO_CD               # type a directory name to cd into it
setopt INTERACTIVE_COMMENTS  # allow `# comments` at the prompt
unsetopt BEEP

# History: in memory only, never written to disk (matches fish_history "")
unset HISTFILE
HISTSIZE=10000
SAVEHIST=0
setopt HIST_IGNORE_ALL_DUPS  # fish keeps only the latest copy of a command
setopt HIST_IGNORE_SPACE     # fish skips commands that start with a space

# Completions
autoload -Uz compinit
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # case-insensitive, like fish
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# Aliases
alias l="ls"
alias c="clear"

if (( $+commands[lazygit] )); then
  alias lg="lazygit"
fi

if (( $+commands[kubectl] )); then
  alias k="kubectl"
  source <(kubectl completion zsh)
fi

if (( $+commands[pcalc] )); then
  alias pcalc="pcalc --colors"
fi

if (( $+commands[eza] )); then
  alias ls="eza --icons"
  alias ll="eza --icons -l --git"
fi

# Debian/Ubuntu ship bat as batcat
if (( $+commands[bat] )); then
  alias cat="bat"
elif (( $+commands[batcat] )); then
  alias cat="batcat"
fi

if (( $+commands[nvim] )); then
  alias n="nvim"
fi

# Tool setup
if (( $+commands[zoxide] )); then
  eval "$(zoxide init --cmd cd zsh)"
fi

if (( $+commands[pay-respects] )); then
  eval "$(pay-respects zsh --alias)"
fi

# Vi mode, set up to feel like fish_vi_key_bindings
bindkey -v
KEYTIMEOUT=3  # 30ms escape delay, fish's default

# Cursor: beam in insert mode, block in normal mode, terminal default while a
# command runs. Defined before starship init, which wraps zle-keymap-select.
_vi_cursor() {
  if [[ $KEYMAP == vicmd ]]; then
    print -n '\e[2 q'
  else
    print -n '\e[6 q'
  fi
}
zle -N zle-keymap-select _vi_cursor
zle -N zle-line-init _vi_cursor
autoload -Uz add-zsh-hook
_vi_cursor_reset() { print -n '\e[0 q' }
add-zsh-hook preexec _vi_cursor_reset

# Fish's insert mode keeps its emacs-style keys; zsh's viins doesn't
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

bindkey -M viins '^?' backward-delete-char  # backspace past where insert began
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line
bindkey -M viins '^K' kill-line
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^F' forward-char
bindkey -M viins '^B' backward-char
bindkey -M viins '^[f' forward-word
bindkey -M viins '^[b' backward-word
bindkey -M viins '^L' clear-screen

# Up/Down search history for what's already typed (fish matches a substring,
# this matches a prefix)
for km in viins vicmd; do
  bindkey -M $km '^[[A' up-line-or-beginning-search
  bindkey -M $km '^[OA' up-line-or-beginning-search
  bindkey -M $km '^[[B' down-line-or-beginning-search
  bindkey -M $km '^[OB' down-line-or-beginning-search
  bindkey -M $km '^[[H' beginning-of-line
  bindkey -M $km '^[OH' beginning-of-line
  bindkey -M $km '^[[1~' beginning-of-line
  bindkey -M $km '^[[F' end-of-line
  bindkey -M $km '^[OF' end-of-line
  bindkey -M $km '^[[4~' end-of-line
  bindkey -M $km '^[[3~' delete-char
  bindkey -M $km '^[e' edit-command-line  # alt-e / alt-v: edit in $EDITOR
  bindkey -M $km '^[v' edit-command-line
done
unset km
bindkey -M viins '^P' up-line-or-beginning-search
bindkey -M viins '^N' down-line-or-beginning-search
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# fzf: ctrl-r history, ctrl-t files, alt-c cd
if (( $+commands[fzf] )); then
  if fzf --zsh &>/dev/null; then
    source <(fzf --zsh)
  else
    # fzf < 0.48 has no --zsh; use the distro's key bindings file
    for f in /usr/share/fzf/key-bindings.zsh /usr/share/doc/fzf/examples/key-bindings.zsh; do
      [[ -r $f ]] && { source $f; break }
    done
    unset f
  fi
fi

# Prompt
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%n@%m %F{green}%~%f> '
fi

# herdr-core terminals run under a long-lived daemon, so on a remote machine they
# never inherit the SSH_AUTH_SOCK of the ssh session that forwarded an agent.
# Point them at a stable symlink, re-aimed at a live forwarded socket whenever it
# goes stale. Machines that never had a forwarded agent (this laptop) keep theirs.
if [[ -n $HC_TERMINAL_ID ]]; then
  _hc_agent_link=~/.ssh/agent.sock
  _hc_agent_refresh() {
    [[ -S $_hc_agent_link ]] && return 0
    local s
    for s in /tmp/ssh-*/agent.*(N=om) /tmp/auth-agent*/listener.sock(N=om); do
      [[ -O $s ]] || continue
      SSH_AUTH_SOCK=$s ssh-add -l >/dev/null 2>&1
      (( $? == 2 )) && continue   # 2 = could not reach the agent
      ln -sfn $s $_hc_agent_link && return 0
    done
    return 1
  }
  if _hc_agent_refresh || [[ -L $_hc_agent_link ]]; then
    export SSH_AUTH_SOCK=$_hc_agent_link
    add-zsh-hook precmd _hc_agent_refresh
  fi
fi

# Autosuggestions and syntax highlighting, fish's two built-in features.
# Uses distro/brew packages, or the clones the install script makes.
_zsh_plugin() {
  local dir
  for dir in /usr/share/zsh/plugins/$1 /usr/share/$1 \
             ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/$1} ~/.local/share/zsh/plugins/$1; do
    [[ -r $dir/$1.zsh ]] && { source $dir/$1.zsh; return 0 }
  done
  return 1
}
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
_zsh_plugin zsh-autosuggestions
_zsh_plugin zsh-syntax-highlighting  # must load after all widgets are defined
unfunction _zsh_plugin

# Machine-local overrides, not tracked in git
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
