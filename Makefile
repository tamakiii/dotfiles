.PHONY: help setup teardown
.PHONY: install install-myfiles install-os 
.PHONY: uninstall uninstall-os uninstall-myfiles
.PHONY: check check-myfiles check-os check-gh-extension check-plugins
.PHONY: test

UNAME := $(shell uname -s)
ifeq ($(UNAME),Darwin)
  OS := mac
else
  OS := linux
endif

# gh's extension directory, as gh reads it: $GH_DATA_DIR/extensions, else
# $XDG_DATA_HOME/gh/extensions, else ~/.local/share/gh/extensions.
GH_EXTENSIONS := $(or $(GH_DATA_DIR),$(or $(XDG_DATA_HOME),$(HOME)/.local/share)/gh)/extensions

help:
	@cat $(firstword $(MAKEFILE_LIST))

setup: \
	~/.myfiles \
	~/.local/share/tmux/plugins/tmux-resurrect \
	~/.local/share/tmux/plugins/tmux-continuum \
	~/.local/share/zsh/plugins/zsh-autosuggestions \
	~/.local/share/zsh/plugins/zsh-syntax-highlighting

teardown:
	rm -rf ~/.local/share/zsh/plugins/zsh-syntax-highlighting
	rm -rf ~/.local/share/zsh/plugins/zsh-autosuggestions
	rm -rf ~/.local/share/tmux/plugins/tmux-continuum
	rm -rf ~/.local/share/tmux/plugins/tmux-resurrect
	rm -rf ~/.myfiles

install: setup \
	~/.zshrc \
	~/.config/tmux \
	~/.config/ghostty/themes \
	~/.config/gitmux \
	~/.config/git \
	~/.config/mise \
	$(GH_EXTENSIONS)/gh-actions-lock \
	~/.local/bin/tmux-window-name \
	~/.local/bin/tmux-pane-label \
	~/.local/bin/tmux-rename-sessions \
	~/.local/bin/tmux-claude-panes \
	~/.local/bin/tmux-claude-status \
	~/.local/bin/tmux-claude-launch \
	~/.local/bin/tmux-claude-send \
	~/.local/bin/tmux-editor \
	~/.local/bin/gh-app-token \
	~/.local/bin/gh \
	~/.local/bin/gh-as \
	~/.local/bin/gh-apps \
	~/.local/bin/gh-webhooks \
	install-myfiles \
	install-os

uninstall: uninstall-os uninstall-myfiles
	rm -f ~/.local/bin/gh-webhooks
	rm -f ~/.local/bin/gh-apps
	rm -f ~/.local/bin/gh-as
	rm -f ~/.local/bin/gh
	rm -f ~/.local/bin/gh-app-token
	rm -f ~/.local/bin/tmux-editor
	rm -f ~/.local/bin/tmux-claude-send
	rm -f ~/.local/bin/tmux-claude-launch
	rm -f ~/.local/bin/tmux-claude-status
	rm -f ~/.local/bin/tmux-claude-panes
	rm -f ~/.local/bin/tmux-rename-sessions
	rm -f ~/.local/bin/tmux-pane-label
	rm -f ~/.local/bin/tmux-window-name
	rm -f $(GH_EXTENSIONS)/gh-actions-lock
	rm -rf ~/.config/mise
	rm -rf ~/.config/git
	rm -rf ~/.config/gitmux
	rm -rf ~/.config/ghostty/themes
	rm -rf ~/.config/tmux
	rm -rf ~/.zshrc
	rm -rf ~/.zsh/antigen.zsh
	rm -rf ~/.zsh

install-myfiles:
	$(MAKE) -C ~/.myfiles install

uninstall-myfiles:
	$(MAKE) -C ~/.myfiles uninstall

install-os:
	$(MAKE) -C os/$(OS) install

uninstall-os:
	$(MAKE) -C os/$(OS) uninstall

LINKS := \
	~/.zshrc ~/.config/tmux ~/.config/ghostty/themes \
	~/.config/gitmux ~/.config/git \
	~/.local/bin/tmux-window-name ~/.local/bin/tmux-pane-label \
	~/.local/bin/tmux-rename-sessions ~/.local/bin/tmux-claude-panes \
	~/.local/bin/tmux-claude-status ~/.local/bin/tmux-claude-launch \
	~/.local/bin/tmux-claude-send ~/.local/bin/tmux-editor \
	~/.local/bin/gh-app-token ~/.local/bin/gh \
	~/.local/bin/gh-as ~/.local/bin/gh-apps ~/.local/bin/gh-webhooks \
	$(GH_EXTENSIONS)/gh-actions-lock

check: check-myfiles check-os check-gh-extension check-plugins
	@for link in $(LINKS); do \
		test -e "$$link" || { echo "BROKEN: $$link"; exit 1; }; \
	done; \
	echo "OK: all symlinks valid"

check-myfiles:
	$(MAKE) -s -C ~/.myfiles check

check-plugins:
	tools/checkout-flake-input --check tmux-resurrect ~/.local/share/tmux/plugins/tmux-resurrect
	tools/checkout-flake-input --check tmux-continuum ~/.local/share/tmux/plugins/tmux-continuum
	tools/checkout-flake-input --check zsh-autosuggestions ~/.local/share/zsh/plugins/zsh-autosuggestions
	tools/checkout-flake-input --check zsh-syntax-highlighting ~/.local/share/zsh/plugins/zsh-syntax-highlighting

test:
	cd "$$HOME" && bats "$(CURDIR)/test"

check-os:
	$(MAKE) -s -C os/$(OS) check

~/.myfiles:
	git clone git@github.com:tamakiii/myfiles.git $@

~/.local/share/tmux/plugins/tmux-resurrect: flake.lock
	tools/checkout-flake-input tmux-resurrect $@

~/.local/share/tmux/plugins/tmux-continuum: flake.lock
	tools/checkout-flake-input tmux-continuum $@

~/.local/share/zsh/plugins/zsh-autosuggestions: flake.lock
	tools/checkout-flake-input zsh-autosuggestions $@

~/.local/share/zsh/plugins/zsh-syntax-highlighting: flake.lock
	tools/checkout-flake-input zsh-syntax-highlighting $@

~/.zshrc: | .zshrc
	ln -sfnv $(abspath $|) $@

~/.config/tmux: | .config/tmux
	ln -sfnv $(abspath $|) $@

~/.config/ghostty:
	mkdir -p $@

~/.config/ghostty/themes: ~/.config/ghostty | .config/ghostty/themes
	ln -sfnv $(abspath $|) $@

~/.config/gitmux: | .config/gitmux
	ln -sfnv $(abspath $|) $@

~/.config/git: | .config/git
	ln -sfnv $(abspath $|) $@

~/.config/mise: | .config/mise
	ln -sfnv $(abspath $|) $@

$(GH_EXTENSIONS):
	mkdir -p $@

$(GH_EXTENSIONS)/gh-actions-lock: | check-gh-extension $(GH_EXTENSIONS) gh/extensions/gh-actions-lock
	ln -sfnv $(abspath gh/extensions/gh-actions-lock) $@

# Anything at the extension's path other than the link to this repository,
# such as a directory left by `gh extension install github/gh-actions-lock`,
# would run the upstream binary without the wrapper. Stop and say so; a
# person removes it.
check-gh-extension:
	@path='$(GH_EXTENSIONS)/gh-actions-lock'; \
	want='$(abspath gh/extensions/gh-actions-lock)'; \
	if { [ -e "$$path" ] || [ -L "$$path" ]; } && [ "$$(readlink "$$path")" != "$$want" ]; then \
		echo "$$path is not the link to $$want." >&2; \
		echo "It may be left by 'gh extension install'. Remove it with 'gh extension remove actions-lock', or delete it, then run make again." >&2; \
		exit 1; \
	fi

~/.local/bin/tmux-window-name: | bin/tmux-window-name
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-pane-label: | bin/tmux-pane-label
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-rename-sessions: | bin/tmux-rename-sessions
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-claude-panes: | bin/tmux-claude-panes
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-claude-status: | bin/tmux-claude-status
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-claude-launch: | bin/tmux-claude-launch
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-claude-send: | bin/tmux-claude-send
	ln -sfnv $(abspath $|) $@

~/.local/bin/tmux-editor: | bin/tmux-editor
	ln -sfnv $(abspath $|) $@

~/.local/bin/gh-app-token: | bin/gh-app-token
	ln -sfnv $(abspath $|) $@

~/.local/bin/gh: | bin/gh
	ln -sfnv $(abspath $|) $@

~/.local/bin/gh-as: | bin/gh-as
	ln -sfnv $(abspath $|) $@

~/.local/bin/gh-apps: | bin/gh-apps
	ln -sfnv $(abspath $|) $@

~/.local/bin/gh-webhooks: | bin/gh-webhooks
	ln -sfnv $(abspath $|) $@
