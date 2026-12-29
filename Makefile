.PHONY: test install-tmux-snapshot stow-agents

test:
	go -C tools/tmux-snapshot test ./...

install-tmux-snapshot:
	GOBIN=$(HOME)/.local/bin go -C tools/tmux-snapshot install ./cmd/tmux-snapshot

# --no-folding links files, never directories: harness directories such as
# ~/.claude and ~/.cursor also hold state this package does not own.
stow-agents:
	stow --restow --no-folding --target="$(HOME)" agents
