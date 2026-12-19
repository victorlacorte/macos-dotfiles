unsetopt BEEP

# Keep zsh's built-in functions available after Homebrew upgrades.
typeset -U fpath
if [[ -d "${module_path:h}/share/zsh/functions" ]]; then
  fpath=("${module_path:h}/share/zsh/functions" $fpath)
fi

# Completions that mise's postinstall hook caches for its tools
fpath=(${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions $fpath)

# Zsh completion system
autoload -Uz compinit && compinit

eval "$(~/.local/bin/mise activate zsh)"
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
