#!/bin/sh
# Cache zsh and bash completions for tools installed with mise, which ships
# none. config.toml runs this as a postinstall hook. .zshrc puts the zsh
# directory on fpath, and .bashrc sources the bash files. A tool that the
# active mise config does not provide has its completions removed.

cache=${XDG_CACHE_HOME:-$HOME/.cache}
failed=0

mkdir -p "$cache/zsh/completions" "$cache/bash/completions" || exit 1

# Each line: a tool, then the arguments that print its completions, which
# end with the shell's name.
while read -r tool args; do
  for shell in zsh bash; do
    if [ "$shell" = zsh ]; then
      file=$cache/zsh/completions/_$tool
    else
      file=$cache/bash/completions/$tool
    fi

    # Not `command -v`: mise's shim can outlive a tool's removal from the config
    bin=$(mise which "$tool" 2>/dev/null) || {
      rm -f "$file"
      continue
    }

    # A temporary name per process, starting with a dot so that compinit
    # never registers it
    tmp=${file%/*}/.$tool.$$.tmp
    # $args is split on purpose. stdin is closed so that a generator cannot
    # read the rest of this list.
    # shellcheck disable=SC2086
    if "$bin" $args "$shell" </dev/null >"$tmp" && [ -s "$tmp" ]; then
      mv -f "$tmp" "$file"
    else
      rm -f "$tmp"
      echo "cache-completions: could not cache $shell completions for $tool" >&2
      failed=1
    fi
  done
done <<'EOF'
deno completions
tree-sitter complete --shell
uv generate-shell-completion
uvx --generate-shell-completion
EOF

exit "$failed"
