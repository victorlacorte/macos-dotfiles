unsetopt BEEP

# Keep zsh's built-in functions available after Homebrew upgrades.
typeset -U fpath
if [[ -d "${module_path:h}/share/zsh/functions" ]]; then
  fpath=("${module_path:h}/share/zsh/functions" $fpath)
fi

eval "$(~/.local/bin/mise activate zsh)"

# mise installs no shell completions, so cache the ones its tools generate.
# A tool's path names its version: regenerate when the path changes.
() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions name args bin stamp
  [[ -d $dir ]] || mkdir -p $dir
  fpath=($dir $fpath)
  while read -r name args; do
    bin=${commands[$name]}
    [[ -n $bin ]] || continue
    stamp=
    [[ -r $dir/.$name.path ]] && stamp=$(<$dir/.$name.path)
    [[ -s $dir/_$name && $stamp == $bin ]] && continue
    if $bin ${=args} >|$dir/_$name.tmp 2>/dev/null; then
      mv -f $dir/_$name.tmp $dir/_$name
      print -r -- $bin >|$dir/.$name.path
    else
      rm -f $dir/_$name.tmp
    fi
  done <<'EOF'
deno completions zsh
tree-sitter complete --shell zsh
uv generate-shell-completion zsh
uvx --generate-shell-completion zsh
EOF
}

# Zsh completion system
autoload -Uz compinit && compinit

eval "$(starship init zsh)"

# Stamp each submitted command line with the time it was run. Starship's time
# module only reports when the prompt was drawn, so redraw the accepted line
# with the current time as RPROMPT, then restore Starship's RPROMPT.
_stamp_command_start_time() {
  local saved_rprompt=$RPROMPT
  RPROMPT='%F{8}%*%f'
  zle .reset-prompt
  zle -R
  RPROMPT=$saved_rprompt
}
zle -N zle-line-finish _stamp_command_start_time

# Pnpm
source "$HOME/.config/completion-for-pnpm.zsh"

# fzf
export FZF_CTRL_R_OPTS="--height 40% --reverse --border --tiebreak=index"
source <(fzf --zsh)

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lhAF'
alias vim='nvim'
alias pn='pnpm'
alias grep='grep --color=always'
