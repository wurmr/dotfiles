export SHELL=${SHELL:-$(command -v zsh)}
export GIT_AUTHOR_NAME="$(git config --global user.name)"
export GIT_AUTHOR_EMAIL="$(git config --global user.email)"

[[ -r ~/.config/secrets/gitlab_token ]] && export GITLAB_TOKEN="$(<~/.config/secrets/gitlab_token)"
