# Tmux

Install the tools first (see the README): `make install-tmux-snapshot`, and
[agent-picker](https://github.com/victorlacorte/agent-picker) from its own
repository. Runtime needs tmux 3.2 or newer and `fzf`.

| Key            | Action                                          |
| -------------- | ----------------------------------------------- |
| `prefix Space` | Project sessionizer (`scripts/tmux-sessionizer`) |
| `prefix u`     | Agent picker                                    |

The prefix is `C-a`.

## Agent picker

`prefix u` opens [agent-picker](https://github.com/victorlacorte/agent-picker),
which is installed separately and must be on the tmux server's `PATH`. Its
README covers usage and the tmux options.

## Snapshots

```sh
tmux-snapshot save
tmux-snapshot restore
```

A snapshot (version 2) records session names, directories, and which session
was attached, in session-index order. Windows, panes, processes, layouts, and
scrollback are not captured. Version 1 snapshots are unsupported: run `save`
again after upgrading.

It is stored as JSON at
`${XDG_STATE_HOME:-$HOME/.local/state}/tmux-snapshot/latest` and replaced
atomically on each save. Neither command takes a path. An older `latest`
symlink can still be restored, and the next save replaces it.

Restore only adds sessions. Existing names are left untouched, sessions whose
path is gone are skipped with a warning, and one failure does not stop the
rest. Each created session gets one default shell window. On an empty server
the saved order is reproduced; otherwise only the relative order among
created sessions is kept, since tmux cannot reassign session IDs.
