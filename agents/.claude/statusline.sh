#!/bin/sh
# Claude Code status line:
#   "<path> (<branch>) | <model> (<effort>) | <used> tokens | <N>% used"
#
# Claude Code pipes session JSON on stdin. <path> is the session's current
# directory with $HOME shown as ~; <branch> is its git branch (the short commit
# hash on a detached HEAD) and is omitted outside a git repository.
#
# <used> is the input tokens currently in context (including cache
# reads/writes). <N>% is Claude Code's own used_percentage, which counts those
# same tokens against the auto-compact window (falling back to the model's full
# window when none applies), so 100% means auto-compaction is due; /context
# measures the same way. The context fields are null until the first API
# response of a session.
input=$(cat)
dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // empty')

branch=
if [ -n "$dir" ]; then
  # --no-optional-locks keeps these reads from contending with concurrent git
  # commands (e.g. ones Claude is running) for the index lock.
  branch=$(git -C "$dir" --no-optional-locks branch --show-current 2>/dev/null)
  [ -n "$branch" ] ||
    branch=$(git -C "$dir" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
fi

printf '%s' "$input" | exec jq -r --arg home "$HOME" --arg branch "$branch" '
  def tokens:
    if . >= 1000000 then "\((. / 100000 | floor) / 10)M"
    else "\(. / 1000 | floor)k" end;

  def tilde:
    if $home != "" and (. == $home or startswith($home + "/"))
    then "~" + .[($home | length):]
    else . end;

  (.workspace.current_dir // .cwd // "?" | tilde) as $path
  | (if $branch != "" then "\($path) (\($branch))" else $path end) as $location
  | (.model.display_name // .model.id // "?") as $name
  | (if .effort.level then "\($name) (\(.effort.level))" else $name end) as $model
  | .context_window as $c
  | if $c.used_percentage == null then
      "\($location) | \($model) | ctx -"
    else
      "\($location) | \($model) | \($c.total_input_tokens | tokens) tokens | \($c.used_percentage)% used"
    end
'
