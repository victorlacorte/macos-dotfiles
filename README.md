# My macOS dotfiles

Each top-level config directory (`git`, `tmux`, `nvim`, `zsh`, ...) is a
[GNU Stow](https://www.gnu.org/software/stow/) package. Stow the ones you want
into `$HOME`. `agents`, `etc` and `skilt` have their own steps, see [Agents](docs/agents.md):

```sh
stow --no --verbose --target=$HOME tmux   # dry run, then drop --no
```

Homebrew installs what `homebrew/.Brewfile` lists, and mise installs the tools in
`mise/.config/mise/config.toml`, each pinned where its version matters:

```sh
stow --target=$HOME homebrew mise
brew bundle --global
mise install
```

Refresh the Brewfile with `brew bundle dump --global --force` after installing
or removing a formula.

## Local tools

Go 1.22 or newer is required. From the repository root:

```sh
make install-tmux-snapshot   # into ~/.local/bin
make test
```

Binaries are local build artifacts. Re-run the install target after updating.

The agent picker lives in its own repository, see
[agent-picker](https://github.com/victorlacorte/agent-picker) to install it.

## Guides

- [Tmux](docs/tmux.md): sessionizer, agent picker (`prefix u`), snapshots.
- [Agents](docs/agents.md): harness config, MCP servers, skills.
- [YubiKey](docs/yubikey.md): PIN management with `ykman`.

## Git signing

Pick the `[S]` key from `gpg --list-secret-keys --keyid-format LONG` and put
its full subkey fingerprint in `git/.gitconfig.local` (git-ignored):

```ini
[user]
signingkey = 123abc...!
```

Verify with a throwaway repository:

```sh
tmp=$(mktemp -d)
git -C "$tmp" init
git -C "$tmp" commit --allow-empty -S -m "test signing"
git -C "$tmp" log --show-signature -1
```

## Neovim

Try the config without installing it:

```sh
XDG_CONFIG_HOME=./nvim/.config nvim nvim/.config/nvim/init.lua
```
