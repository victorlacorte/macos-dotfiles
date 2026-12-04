#!/bin/sh
# Claude Code status line: "<model> (<effort>) | <used> tokens | <N>% used".
#
# Claude Code pipes session JSON on stdin. <used> is the input tokens currently
# in context (including cache reads/writes). <N>% is Claude Code's own
# used_percentage, which counts those same tokens against the auto-compact
# window (falling back to the model's full window when none applies), so 100%
# means auto-compaction is due; /context measures the same way. The context
# fields are null until the first API response of a session.
exec jq -r '
  def tokens:
    if . >= 1000000 then "\((. / 100000 | floor) / 10)M"
    else "\(. / 1000 | floor)k" end;

  (.model.display_name // .model.id // "?") as $name
  | (if .effort.level then "\($name) (\(.effort.level))" else $name end) as $model
  | .context_window as $c
  | if $c.used_percentage == null then
      "\($model) | ctx -"
    else
      "\($model) | \($c.total_input_tokens | tokens) tokens | \($c.used_percentage)% used"
    end
'
