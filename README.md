# dotfiles

Personal dotfiles for Arch Linux and macOS.

## Structure

```
.
├── Makefile                    # Orchestrator: detects OS, clones myfiles, delegates
├── .zshrc                      # Shared shell config
├── .config/
│   ├── ghostty/themes/         # Shared terminal themes
│   ├── git/ignore              # Shared git ignore
│   ├── gitmux/gitmux.conf      # Shared gitmux config
│   ├── helix/config.toml       # Shared editor config
│   └── tmux/tmux.conf          # Shared tmux config (OS-detected PATH)
├── bin/                        # Shared scripts
│   ├── gh                      # gh wrapper (tamakiii-doppelganger bot)
│   ├── gh-app-token            # GitHub App token generator
│   └── tmux-*                  # Tmux helper scripts
└── os/
    ├── arch/
    │   ├── Makefile
    │   ├── .zprofile
    │   ├── .config/ghostty/config
    │   ├── .config/hypr/       # Hyprland WM config
    │   └── bin/                # pbcopy/pbpaste shims
    └── mac/
        ├── Makefile
        ├── .zprofile
        ├── .config/ghostty/config
        └── bin/                # github-mcp-headers, gw, etc.
```

Files are sourced from three locations:
- **Top level** — shared configs identical across both OSes
- **`os/<os>/`** — OS-specific configs (`.zprofile`, `ghostty/config`)
- **[`tamakiii/myfiles`](https://github.com/tamakiii/myfiles)** (private) — `.claude`, `.codex`, `.openclaw` configs, skills, and MCP settings

## Setup

```sh
make install
```

This will:
1. Clone `tamakiii/myfiles` to `.local/src/tamakiii/myfiles`
2. Run `make -C myfiles install` (AI tool configs)
3. Run `make -C os/<detected-os> install` (shell/editor/terminal configs)

All configs are symlinked to `$HOME`.

```sh
make uninstall
```

Removes all symlinks.

## Command-line tools

[`.config/mise/config.toml`](.config/mise/config.toml) declares the per-user command-line tools (jq, gh, fzf, helix, delta, gitmux, typos, pandoc, go, node, uv) at pinned versions, and [`mise.lock`](.config/mise/mise.lock) records each download's URL and SHA-256 for Linux x64 and Apple silicon. `make install` links `~/.config/mise` here; it does not install mise or the tools. On a machine with mise:

```sh
mise install            # install what is declared, refusing anything not in mise.lock
mise lock --global      # after changing a version in config.toml
```

`gh actions-lock` writes and checks a repository's GitHub Actions workflow lockfile, `.github/workflows/actions.lock`. Run it as `gh-as <identity> actions-lock`. [`gh/extensions/gh-actions-lock/`](gh/extensions/gh-actions-lock/) is a gh extension that `make install` links into gh's extension directory. It holds the binary's version and checksums in a `mise.toml` and `mise.lock` of its own, and on first use mise installs that binary into `$XDG_DATA_HOME/gh-actions-lock/mise` (by default under `~/.local/share`), so no `gh-actions-lock` command is on `PATH`. The extension refuses to run without `GH_TOKEN`, because the bare binary would otherwise use gh's stored login.

`.zprofile` puts `~/.local/share/mise/shims` on `PATH` right after `~/.local/bin`, so the `gh` wrapper there stays ahead of the real `gh`. Where mise is not installed that directory does not exist and nothing changes.
