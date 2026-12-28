.PHONY: help install uninstall check
.PHONY: install-defaults uninstall-defaults check-defaults

help:
	@cat $(firstword $(MAKEFILE_LIST))

install: \
	~/.zshenv \
	~/.zprofile \
	~/.config/ghostty/config \
	~/.local/bin/github-mcp-headers \
	~/.local/bin/gw \
	~/.local/bin/agy-as

uninstall:
	rm -rf ~/.local/bin/agy-as
	rm -rf ~/.local/bin/gw
	rm -rf ~/.local/bin/github-mcp-headers
	rm -f ~/.config/ghostty/config
	rm -rf ~/.zprofile
	rm -rf ~/.zshenv

check:
	@err=0; \
	for link in \
		~/.zshenv ~/.zprofile ~/.config/ghostty/config \
		~/.local/bin/github-mcp-headers ~/.local/bin/gw ~/.local/bin/agy-as \
	; do \
		if [ ! -e "$$link" ]; then \
			echo "BROKEN: $$link"; err=1; \
		fi; \
	done; \
	exit $$err

install-defaults:
	./user-defaults apply defaults.tsv

uninstall-defaults:
	./user-defaults delete defaults.tsv

check-defaults:
	./user-defaults check defaults.tsv

~/.zshenv: | .zshenv
	ln -sfnv $(abspath $|) $@

~/.zprofile: | .zprofile
	ln -sfnv $(abspath $|) $@

~/.config/ghostty:
	mkdir -p $@

~/.config/ghostty/config: | ~/.config/ghostty .config/ghostty/config
	ln -sfnv $(abspath $(lastword $|)) $@

~/.local/bin:
	mkdir -p $@

~/.local/bin/github-mcp-headers: | ~/.local/bin bin/github-mcp-headers
	ln -sfnv $(abspath $(lastword $|)) $@

~/.local/bin/gw: | ~/.local/bin bin/gw
	ln -sfnv $(abspath $(lastword $|)) $@

~/.local/bin/agy-as: | ~/.local/bin bin/agy-as
	ln -sfnv $(abspath $(lastword $|)) $@
