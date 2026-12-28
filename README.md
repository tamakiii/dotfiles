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
├── flake.nix, flake.lock       # The zsh and tmux plugins, pinned
├── tools/                      # What the Makefile runs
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

[`.config/mise/config.toml`](.config/mise/config.toml) declares the per-user command-line tools at pinned versions, and [`mise.lock`](.config/mise/mise.lock) records each download's URL and SHA-256 for Linux x64 and Apple silicon. `make install` links `~/.config/mise` here; it does not install mise or the tools. On a machine with mise:

```sh
mise install            # install what is declared, refusing anything not in mise.lock
mise lock --global      # after changing a version in config.toml
```

Every Monday at 06:00 in Japan [`mise-upgrade.yml`](.github/workflows/mise-upgrade.yml) opens pull requests that raise the pinned versions and rewrite the lock, by the rules in [`config.upgrade.toml`](.config/mise/config.upgrade.toml). mise reads that file only under `MISE_ENV=upgrade`, which the workflow sets, so that a mise that does not know `[upgrade_prs]`, such as the one that tamakiii/home's setup steps install, does not warn about it on every command. Node.js has a pull request of its own, because the newest release is proposed and not only the LTS ones, so it can be closed alone. A merged version reaches a machine when its checkout is updated and `mise install` is run there. On retriever run `mise install go` instead, as tamakiii/home's `retriever.local/bootc/README.md` explains. When merging one of these pull requests leaves another in conflict, run the workflow again from the Actions tab: it writes the other anew. The checkbox that mise puts on them for this does nothing here.

The workflow needs "Allow GitHub Actions to create and approve pull requests" in the repository's Actions settings. It publishes with its own token, so GitHub holds other workflows on these pull requests until someone approves them there. The mise that it runs is pinned in it and raised by hand, also when a newer `jdx/mise-action` asks for a newer mise.

`gh actions-lock` writes and checks a repository's GitHub Actions workflow lockfile, `.github/workflows/actions.lock`. Run it as `gh-as <identity> actions-lock`. [`gh/extensions/gh-actions-lock/`](gh/extensions/gh-actions-lock/) is a gh extension that `make install` links into gh's extension directory (`$GH_DATA_DIR/extensions`, else `$XDG_DATA_HOME/gh/extensions`, else `~/.local/share/gh/extensions`). It holds the binary's version and checksums in a `mise.toml` and `mise.lock` of its own, and on first use mise installs that binary, with mise's state and cache, under `$XDG_DATA_HOME/gh-actions-lock` (by default `~/.local/share/gh-actions-lock`), so no `gh-actions-lock` command is on `PATH`. `make uninstall` removes the link and leaves that directory; delete it by hand to remove the binary. If something other than that link already sits at the extension's path, such as a directory left by `gh extension install github/gh-actions-lock`, `make install` and `make check` stop and say so, and leave it for you to remove. The tool keeps its own run logs in the user cache directory (`~/.cache/gh-actions-lock/logs`, on macOS `~/Library/Caches/gh-actions-lock/logs`).

`GH_TOKEN` is the only credential the extension lets through. It refuses to run without one. It hands `GH_TOKEN` to the tool and to mise wherever they would otherwise read gh's stored login, which on the owner's machines is the human `tamakiii`'s. It also hides gh's stored logins from the tool, which would read them for a host other than github.com and `*.ghe.com`. `GH_TOKEN` is taken to be a github.com token, as `gh-as` hands out.

`.zprofile` puts `~/.local/share/mise/shims` on `PATH` right after `~/.local/bin`, so the `gh` wrapper there stays ahead of the real `gh`. Where mise is not installed that directory does not exist and nothing changes.

## zsh and tmux plugins

[`flake.nix`](flake.nix) names each plugin's repository and branch, and [`flake.lock`](flake.lock) pins the commit. `make setup` puts that commit under `~/.local/share/zsh/plugins` and `~/.local/share/tmux/plugins`, and `.zshrc` and `tmux.conf` load the plugins from there. Nothing fetches a plugin when a shell or tmux starts.

[`tools/checkout-flake-input`](tools/checkout-flake-input) reads the lock with `jq` and fetches the commit with `git`, so a machine needs those two and not Nix. Nix is needed only to change the lock by hand.

Dependabot opens a pull request for each plugin whose branch has moved, once the commit is seven days old. Its text lists the upstream commits and links the comparison; read them before merging. A machine gets the commit at its next `make setup` or `make install`, and `make check` fails while a plugin is not at the pinned commit. `make setup`, and so `make install`, stops at a plugin with uncommitted edits and leaves it as it is.

To add a plugin, add its input to `flake.nix`, run `nix flake lock`, add it to `setup-plugins`, `teardown-plugins` and `check-plugins` in the `Makefile`, and load it in `.zshrc` or `tmux.conf`.

## macOS settings

[`os/mac/defaults.tsv`](os/mac/defaults.tsv) lists the macOS settings the owner keeps on purpose on a Mac, one per line: the `defaults` domain, the key, the type and the value. `make -C os/mac check-defaults` prints each one the machine has otherwise and exits 1 if any differs. `make -C os/mac install-defaults` writes them, and `make -C os/mac uninstall-defaults` deletes the keys, which returns each to the macOS default. `make install` does neither. The Dock and Finder read their settings when they start, and the key repeat at login, so a write shows after a logout.

## agy-as

`agy-as <identity> [agy args...]` runs the Antigravity CLI, `agy`, signed in as one of several Google accounts. It is for macOS only, and `make install` links it to `~/.local/bin/agy-as` there.

On macOS agy keeps its sign-in in one item of the login Keychain under a fixed name, which the Antigravity app and editor extensions share, so one `HOME` holds one account. agy reaches the Keychain through `HOME`: under a `HOME` without `Library/Keychains` it finds no sign-in. When it signs in under such a `HOME`, it gives up on the Keychain after 5 seconds and keeps the sign-in in `.gemini/antigravity-cli/antigravity-oauth-token-unified` under that `HOME`, with mode 0600.

Identities are listed in `~/.config/agy-as/identities` (`$XDG_CONFIG_HOME/agy-as/identities`), one per line:

```
# identity  email                [own-home]
work        you@work.example
personal    you@personal.example  own-home
```

* An identity without `own-home` runs agy with your `HOME` and the Keychain sign-in.
* An identity with `own-home` runs agy with `HOME` set to `~/.local/share/agy-as/<identity>` (`$XDG_DATA_HOME/agy-as/<identity>`), created with mode 0700. Sign it in once with `agy-as <identity> login`. The commands agy runs, such as git and gh, inherit that `HOME`, so they do not see your `~/.gitconfig`, `~/.config` or login Keychain. ssh still finds `~/.ssh`, because it looks up your home directory from the account, not from `HOME`. `make uninstall` removes the link and leaves `~/.local/share/agy-as`, with the sign-ins in it; delete it by hand to remove them.
* Before every run other than `login` and `logout`, agy-as asks `agy login --status` which account agy is signed in as, and runs nothing when it is not the identity's email.
