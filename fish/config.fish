# source /etc/profile with bash
# Only for interactive login shells: a non-interactive login shell
# (`fish -l -c cmd`, `su - user -c cmd`, display manager session scripts)
# would have its command dropped by the exec.
if status is-login; and status is-interactive
    exec bash -c "test -e /etc/profile && source /etc/profile;\
    exec fish"
end

# PATH first, so the `type -q` checks below can find tools installed here.
# Global (-g) rather than universal, so this file is the single source of truth.
# fish_add_path skips directories that don't exist.
fish_add_path -g ~/.cargo/bin ~/.local/bin

if type -q nvim
    set -gx EDITOR nvim
    set -gx VISUAL nvim
end

if status is-interactive
    # Commands to run in interactive sessions can go here
    set -g fish_greeting

    # keychain
    # keychain --eval --quiet id_rsa | source

    alias l="ls"
    alias c="clear"

    if type -q lazygit
        alias lg="lazygit"
    end

    if type -q kubectl
        alias k="kubectl"
    end

    if type -q pcalc
        alias pcalc="pcalc --colors"
    end

    if type -q eza
        alias ls="eza --icons"
        alias ll="eza --icons -l --git"
    end

    if type -q bat
        alias cat="bat"
    end

    if type -q zoxide
        zoxide init --cmd cd fish | source
    end

    if type -q pay-respects
        pay-respects fish --alias | source
    end

    if type -q nvim
        alias n=nvim
    end

    fish_vi_key_bindings

    # History is intentionally kept in memory only, never written to disk
    set fish_history ""

    if type -q starship
        starship init fish | source
    end

    # FIXME: this unconditionally overrides SSH_AUTH_SOCK:
    #  - SSHing into this machine with `ssh -A` clobbers the forwarded agent
    #    (could guard with `if not set -q SSH_CONNECTION`)
    #  - only interactive fish sees it, so apps launched from Hyprland don't;
    #    ~/.config/environment.d/ssh-agent.conf with
    #    SSH_AUTH_SOCK=${XDG_RUNTIME_DIR}/ssh-agent.socket would cover everything
    set -gx SSH_AUTH_SOCK /run/user/(id -u)/ssh-agent.socket
end

# Machine-local overrides, not tracked in git (see .gitignore).
# Sourced for all shells so exported variables apply to `fish -c` too;
# wrap interactive-only things in `if status is-interactive` there.
if test -f ~/.config/fish/local.fish
    source ~/.config/fish/local.fish
end
