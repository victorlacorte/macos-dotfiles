.PHONY: test install-tmux-snapshot stow-agents install-skills test-skills \
	claude-settings claude-settings-check test-claude-settings

test:
	go -C tools/tmux-snapshot test ./...
	$(MAKE) test-skills
	$(MAKE) test-claude-settings

install-tmux-snapshot:
	GOBIN=$(HOME)/.local/bin go -C tools/tmux-snapshot install ./cmd/tmux-snapshot

# --no-folding links files, never directories: harness directories such as
# ~/.claude and ~/.cursor also hold state this package does not own.
stow-agents:
	stow --restow --no-folding --target="$(HOME)" agents

install-skills:
	install -d "$(HOME)/.local/bin" "$(HOME)/.local/share/macos-dotfiles/skills"
	install -m 755 scripts/skills "$(HOME)/.local/bin/skills"
	install -m 644 skills/catalog.json "$(HOME)/.local/share/macos-dotfiles/skills/catalog.json"
	rm -rf "$(HOME)/.local/share/macos-dotfiles/skills/overlays"
	cp -R skills/overlays "$(HOME)/.local/share/macos-dotfiles/skills/overlays"

test-skills:
	sh tests/skills_test.sh

# Merges claude/settings.patch.json into ~/.claude/settings.json; keys the
# patch does not mention (model, effortLevel, theme, ...) stay local.
claude-settings:
	scripts/claude-settings apply

claude-settings-check:
	scripts/claude-settings check

test-claude-settings:
	sh tests/claude_settings_test.sh
