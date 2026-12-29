# Agents

## Stow the agents package

```sh
make stow-agents
```

This stows `agents/` into `$HOME` with `--no-folding` (Claude status line,
Cursor rules, Codex `AGENTS.md`, shared `AGENTS.md`), so harness
directories such as `~/.claude` and `~/.cursor` stay real.

The authored skills (`orchestrate`, `dispatch`, `babysit`, `reviewable-prs`)
live in a separate skills repository, which links them into `~/.agents/skills`
and `~/.claude/skills`.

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

Install `jq` and the GitHub CLI (`gh skill`), and put `$HOME/.local/bin` on
`PATH`.

```sh
make stow-agents install-skills
skills install --all            # install missing catalog skills
skills update --all --dry-run   # preview upstream changes
skills update --all
skills install unslop --scope project
```

Layout of `~/.agents/skills`, a real directory read by Codex and Cursor:

```text
orchestrate/ -> <skills>/packages/orchestration/orchestrate   authored, linked
unslop/                                                       downloaded
```

Claude Code reads `~/.claude/skills`, not `~/.agents/skills`, so after each
install or update the wrapper links every installed catalog skill there:

```text
~/.claude/skills/unslop -> ../../.agents/skills/unslop
```

`install` also repairs missing links for skills that are already installed, and
links into `.agents/skills` whose target is gone are removed. A real directory
or a link elsewhere with a catalog skill's name is left alone and reported.
Project scope does the same in the Git root's `.claude/skills`.

- Upstream skills come only from `skills/catalog.json` and install into
  `~/.agents/skills`. Authored skills are linked there from their own
  repository, never installed by this wrapper.
- `skills/catalog.json` is the source recipe. `make install-skills` copies the
  wrapper, catalog, and `skills/overlays` into `~/.local`; it downloads nothing.
  Re-run it after editing the catalog. `SKILLS_CATALOG` selects another
  catalog. Running `./scripts/skills` directly uses the checkout catalog.
- `install` adds missing skills only; `update` refreshes installed ones and
  re-applies overlays. Always update through the wrapper: raw `gh skill update`
  replaces the directory and drops overlay files. Review upstream changes.
- Updates use the source metadata recorded at install time. Changing a catalog
  entry's repository or selector does not redirect an installed skill; reinstall it.
- `--all` means the names in the catalog, not every skill upstream.
- Project scope installs into the Git root's `.agents/skills`, even from a
  subdirectory.
- Installs require real `.agents` and `.agents/skills` directories. Links for
  authored skills may coexist; a link occupying a catalog name is refused.

### Overlays

`skills/overlays/<name>/` adds files upstream does not ship (for example
`unslop`'s `agents/openai.yaml`). Never copy upstream files there. Applied
paths are tracked in `.skills-overlay` in the skill directory; overlay files
that upstream starts shipping are skipped with a warning. Removing an overlay
directory and running `skills update NAME` removes its files.

Every installed skill is visible to both harnesses. To keep one out of
automatic use, set `disable-model-invocation: true` in `SKILL.md` (Cursor) or
`policy.allow_implicit_invocation: false` in `agents/openai.yaml` (Codex).

### Migrating from Stow-linked upstream skills

Earlier checkouts linked skills through Stow. If `.agents` or `.agents/skills`
is a directory symlink, replace it with a real directory, relink the authored
skills from the skills repository, then remove dangling links and reinstall.
Also delete duplicate catalog skills left in `~/.cursor/skills`, which Cursor
would otherwise list twice.

```sh
find "$HOME/.agents/skills" -maxdepth 1 -type l ! -exec test -e {} \; -print -delete
skills install --all
```

## skilt

The `skilt` package holds the catalog, lockfile and patches of [skilt](https://github.com/victorlacorte/skilt), which reads them from `~/.config/skilt`. `skilt sync` writes `catalog.lock.json` into the package, so commit it with the catalog.

```sh
stow --no --verbose --target=$HOME skilt   # dry run, then drop --no
```

Until the [switch to skilt](https://github.com/victorlacorte/skilt/issues/4), `scripts/skills` still manages `~/.agents/skills`. Only one of the two tools should write there, so pass `--dry-run` to `skilt sync` until then.
