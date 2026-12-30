# Agents

## Stow the agents package

```sh
make stow-agents
```

This stows `agents/` into `$HOME` with `--no-folding` (Claude status line,
Cursor rules, Codex `AGENTS.md`, shared `AGENTS.md`), so harness
directories such as `~/.claude` and `~/.cursor` stay real.

## Codex system config

`etc/codex/config.toml` is installed as `/etc/codex/config.toml` through the
`etc` Stow package. It adds `~/.codex/plans/` as a writable root for
`workspace-write` sessions, sets the status line, and holds the disabled
`shadcn` and `chrome_devtools` MCP servers. Use `codex ...` directly; no
wrapper adds arguments.

```sh
mkdir -p "$HOME/.codex/plans"
sudo "$(command -v stow)" --target=/etc etc
```

Stow stops if an unmanaged `/etc/codex/config.toml` exists; inspect it before
replacing it. The link is relative, so if the repository moves, remove it and
stow again from the new checkout. Client-specific values such as project trust
belong in the private `~/.codex/config.toml`, which this repository does not
manage. `agents/.codex/AGENTS.md` documents the plan handoff workflow.

## Claude Code MCP servers

Claude Code does not read MCP servers from `~/.claude/settings.json`. User
scope servers live in `~/.claude.json`, which also holds Claude Code's own
state, so this repository does not manage it. Add the servers once per
machine:

```sh
claude mcp add --scope user chrome-devtools -- npx -y chrome-devtools-mcp@latest --isolated --headless
claude mcp add --scope user --transport http linear https://mcp.linear.app/mcp
claude mcp list
```

Remove a server with `claude mcp remove chrome-devtools --scope user`.

## Skills

[skilt](https://github.com/victorlacorte/skilt) installs upstream skills into `~/.agents/skills`, which Codex and Cursor read, and links them into `~/.claude/skills` for Claude Code. The `skilt` package holds its catalog, lockfile and patches. See the skilt README for the catalog format, patching and everything else not covered here.

Authored skills (such as `orchestrate`) live in a separate skills repository, which links them into `~/.agents/skills` and `~/.claude/skills`. They are not in the catalog, and skilt leaves them alone.

### New machine

skilt needs Go and Git. Install it into `~/.local/bin`, stow the package so that `~/.config/skilt` leads to it, then preview and apply:

```sh
GOBIN="$HOME/.local/bin" go install github.com/victorlacorte/skilt/cmd/skilt@latest
stow --no --verbose --target=$HOME skilt   # dry run, then drop --no
skilt sync --dry-run
skilt sync
```

### Daily use

```sh
skilt status          # compare installed skills with the lockfile, offline
skilt sync            # make installed skills and links match the catalog
skilt upgrade --all   # move to newer upstream commits (or name https://github.com/OWNER/REPO)
skilt doctor          # report references between skills that may be broken
```

To add or remove a skill, edit `skilt/.config/skilt/catalog.json` and run `skilt sync`. `sync` and `upgrade` show their plan and ask before changing the lockfile or a skill, and `--dry-run` stops at the plan. Both write `catalog.lock.json` into this repository through the stowed link, so commit it, along with any change to the catalog or patches.

### Changing a skill

Do not edit an installed skill, because the next `sync` offers to replace the edited copy. [Patch it](https://github.com/victorlacorte/skilt/blob/main/docs/patching.md) instead.

Every installed skill is visible to Claude Code, Codex and Cursor. To keep one out of automatic use, add a patch that sets `disable-model-invocation: true` in `SKILL.md` (Claude Code and Cursor) or `policy.allow_implicit_invocation: false` in `agents/openai.yaml` (Codex). The [unslop patch](../skilt/.config/skilt/patches/unslop.patch) does the latter.
