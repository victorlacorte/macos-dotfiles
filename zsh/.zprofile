eval "$(/opt/homebrew/bin/brew shellenv)"

# Where mise keeps installed tools and their shims. This is mise's default, set
# explicitly so that the shims on PATH below and mise itself always use the same
# directory, whatever XDG_DATA_HOME is set to.
export MISE_DATA_DIR="$HOME/.local/share/mise"

# Path: https://zsh.sourceforge.io/Guide/zshguide02.html, section 2.5.11
# Zsh-specific: keep only unique entries on path
#
# The mise shims dir puts mise tools on PATH for non-interactive login shells
# too (agent workers such as Codex run `zsh -lc`, which never reads .zshrc).
# In interactive shells, `mise activate` in .zshrc later puts the real install
# dirs ahead of these shims.
#
# The shims dir is listed directly rather than via
# `eval "$(mise activate zsh --shims)"`: that command only prepends the same
# dir (plus a second copy of ~/.local/bin, which `typeset -U` does not remove
# because it assigns the scalar PATH), and it spawns mise on every login.
typeset -U path
path=(
  $MISE_DATA_DIR/shims
  /usr/local/go/bin
  $HOME/.local/bin
  $HOME/coding/macos-dotfiles/scripts
  $path
)

# Set a proper locale
export LANG="en_US.UTF-8"

# Setup SSH authentication
unset SSH_AGENT_PID

if [ "${gnupg_SSH_AUTH_SOCK_by:-0}" -ne $$ ]; then
  export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
fi

export GPG_TTY=$(tty)

SSH_KEYGRIP_FILE="$HOME/.gnupg/ssh-keygrip"
if [ -f "$SSH_KEYGRIP_FILE" ]; then
  gpg-connect-agent "keyattr $(cat "$SSH_KEYGRIP_FILE") Use-for-ssh: true" /bye >/dev/null
else
  echo "Error: $SSH_KEYGRIP_FILE not found. Create it with GPG keygrip." >&2
fi
