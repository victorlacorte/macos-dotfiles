command_exists() {
  command -v "$@" >/dev/null 2>&1
}

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# enable the spell checker
shopt -s cdspell

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

if command_exists brew; then
  HOMEBREW_PREFIX="$(brew --prefix)"

  if [[ -r "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh" ]]; then
    . "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh"
  else
    for COMPLETION in "${HOMEBREW_PREFIX}/etc/bash_completion.d/"*; do
      [[ -r "${COMPLETION}" ]] && source "${COMPLETION}"
    done
  fi
fi

eval "$(~/.local/bin/mise activate bash)"

# mise installs no shell completions, so cache the ones its tools generate.
# A tool's path names its version: regenerate when the path changes.
_cache_mise_completions() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/bash/completions name args bin stamp
  [[ -d $dir ]] || mkdir -p "$dir"
  while read -r name args; do
    bin=$(type -P "$name") || continue
    stamp=
    [[ -r $dir/$name.path ]] && read -r stamp <"$dir/$name.path"
    if [[ ! -s $dir/$name || $stamp != "$bin" ]]; then
      if "$bin" $args >"$dir/$name.tmp" 2>/dev/null; then
        mv -f "$dir/$name.tmp" "$dir/$name"
        printf '%s\n' "$bin" >"$dir/$name.path"
      else
        rm -f "$dir/$name.tmp"
        continue
      fi
    fi
    . "$dir/$name"
  done <<'EOF'
deno completions bash
tree-sitter complete --shell bash
uv generate-shell-completion bash
uvx --generate-shell-completion bash
EOF
}
_cache_mise_completions
unset -f _cache_mise_completions

# if command_exists oh-my-posh; then
#   eval "$(oh-my-posh init bash --config $HOME/.config/oh-my-posh/themes/takuya-modified.json)"
# fi

eval "$(starship init bash)"

if [ -f "$HOME/.bash_aliases" ]; then
  . "$HOME/.bash_aliases"
fi

eval "$(zoxide init bash)"

# Set up fzf key bindings and fuzzy completion
export FZF_CTRL_R_OPTS="--height 40% --reverse --border --tiebreak=index"
eval "$(fzf --bash)"
# source <(fzf --bash)

if [ -f "$HOME/.env.local" ]; then
  . "$HOME/.env.local"
fi
