
# Dotfiles

> Automatically configure a fresh Linux workstation by installing all required packages and configuration files

Works on Fedora, Ubuntu/Debian and Arch-based distros.

## Installation

Clone Github repository:

```bash
git clone https://github.com/troclaux/dotfiles ~/dotfiles
```

Run the setup script. It's safe to re-run, and it backs up existing dotfiles instead of overwriting them:

```bash
~/dotfiles/setup_workstation.sh --all          # everything: a complete new machine
~/dotfiles/setup_workstation.sh -i             # asks which options to install
~/dotfiles/setup_workstation.sh                # base setup only
~/dotfiles/setup_workstation.sh --sway --kitty # base setup plus sway and kitty
~/dotfiles/setup_workstation.sh --nvim-only    # only Neovim and mise's tools (Node)
```

The base setup installs common CLI packages (including fd, zoxide, delta, gh, tree and xdg-utils, which `.zshrc`, `.gitconfig` and the `bin/` scripts use), links the zsh, tmux, gitconfig and gtk configs, installs Oh My Zsh (with the zsh-autosuggestions and zsh-syntax-highlighting plugins), makes zsh your login shell, installs the JetBrainsMono Nerd Font, symlinks every `bin/` script into `/usr/local/bin`, links the [mise](https://mise.jdx.dev) config and installs its tools (the latest LTS Node and global npm packages), and installs Neovim. Options:

| Option | Adds |
| --- | --- |
| `--kitty` | kitty and its config |
| `--sway` | sway, waybar, fuzzel, swayosd, cliphist and other desktop tools (including python3-evdev for the controller volume chord), with their configs. Sway is added as a session on the login screen; the default session isn't changed. On Fedora, swayosd comes from its author's COPR repo |
| `--steam` | Steam, which sway's couch mode (`Super+g`) runs. On Fedora it adds the RPM Fusion repos, on Debian and Ubuntu Valve's repo and 32-bit packages, and on Arch it turns on the multilib repo and installs the Vulkan driver for your GPU |
| `--extras` | optional CLI tools: go, bat, htop, btop, tldr, ffmpeg, yt-dlp, rsync, rclone and more |
| `--flatpaks` | Flatpak and Flathub, and desktop apps: Brave, Chrome, Discord, Telegram, Bitwarden, VLC, OBS, GIMP, Postman, Gear Lever and more |
| `--dev` | VS Code, Docker Engine and rustup. Log out and back in to use Docker without `sudo`. On Arch, VS Code is the open-source build, since Microsoft's is only in the AUR |
| `--all` | all of the above |
| `--nvim-only` | skips everything else and only installs Neovim and mise's tools (Mason needs npm). Can't be combined with other options |
| `-i`, `--interactive` | asks yes or no for each option above (except `--nvim-only`), then installs the ones you picked. Can't be combined with other options |

## Testing the setup script

`./test_setup.sh` runs `setup_workstation.sh` twice in a fresh `fedora`, `ubuntu`, `debian` or `arch` container. It fails unless:

- existing dotfiles get backed up and replaced by links
- every plugin in `lazy-lock.json` is installed, and every Mason package in `reinstall_nvim.sh`'s list
- Node runs, and so do fd, zoxide and delta, which `.zshrc`, `.gitconfig` and the `bin/` scripts use (only Node with `--nvim-only`)
- zsh is the login shell (not with `--nvim-only`)
- the second run succeeds and changes nothing: it compares the files and links in the home folder, `/opt` and `/usr/local`, the package repo files and keys, the installed packages, Flatpak apps and remotes, and the `docker` group after each run

It needs podman or docker, and passes any extra options on to the setup script:

```bash
./test_setup.sh arch --all
./test_setup.sh fedora --nvim-only
```

## Repository layout

Each top-level config folder is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors the path under `$HOME`:

| Package | Linked to |
| --- | --- |
| `zsh`, `tmux` | `~/.zshrc`, `~/.tmux.conf` |
| `gitconfig` | `~/.gitconfig` and `~/.config/git/allowed_signers` (use `stow --no-folding gitconfig`) |
| `nvim`, `kitty`, `sway`, `waybar`, `fuzzel` | `~/.config/<package>` |
| `gtk` | `~/.config/gtk-3.0/gtk.css` (use `stow --no-folding gtk`) |
| `opencode` | `~/.config/opencode/opencode.jsonc` (use `stow --no-folding opencode`) |
| `mise` | `~/.config/mise/config.toml` (use `stow --no-folding mise`) |

To link a package by hand, run `stow <package>` from this directory.

If a link breaks, gets deleted, or a program replaces it with a real file, run `relink-dotfiles` (or `~/dotfiles/bin/relink-dotfiles` if its own link is gone). It relinks every package whose program is installed, backs up real files in the way with a timestamp suffix, removes dangling links into the repo, and links the `bin/` scripts into `/usr/local/bin` again.

See [`tutorials/sway.md`](tutorials/sway.md), [`tutorials/neovim.md`](tutorials/neovim.md) and [`tutorials/tmux.md`](tutorials/tmux.md) for the sway, Neovim and tmux keybindings and commands.

The Warsaw security module that Brazilian banks require isn't installed by the setup script. See [`tutorials/warsaw_setup.md`](tutorials/warsaw_setup.md) to install it.

Secrets don't belong in this public repository. Keep them in `~/.env.zsh`, which `.zshrc` sources and which isn't tracked.

### Per-machine settings

These files aren't in the repository, so each machine can have its own. They're read after the shared settings and are optional:

| File | For |
| --- | --- |
| `~/.env.zsh` | secrets, and zsh settings, aliases and `PATH` entries for this machine. Sourced at the end of `.zshrc`, so it overrides it |
| `~/.gitconfig.local` | a work email, or another signing key. Included at the end of `.gitconfig` |
| `~/.config/sway/config.local` | monitor names and positions (`set $display1 ...`, `set $display2_position ...`), `output` and `workspace` lines. It's inside the repo folder, but gitignored |

### Commit signing

`.gitconfig` signs every commit with `~/.ssh/id_ed25519.pub`. Add that key to GitHub as a signing key, or your commits show as Unverified:

```bash
gh auth refresh -h github.com -s admin:ssh_signing_key
gh ssh-key add ~/.ssh/id_ed25519.pub --type signing
```

On a machine without that key, `git commit` fails. Create the key, or set another one in `~/.gitconfig.local` (`[user] signingkey = ...`). To check signatures locally with `git log --show-signature`, each signing key also needs a line in `gitconfig/.config/git/allowed_signers`.

### Neovim

`./scripts/reinstall_nvim.sh` does a clean install. `setup_workstation.sh` runs it only when Neovim isn't set up yet; run it yourself for a clean reinstall, or to update Neovim on Debian and Ubuntu. It removes Neovim, the config, plugins and caches, and keeps undo history, swap files and shada. Each run also reinstalls plugins at the versions in `lazy-lock.json`.

This config needs Neovim 0.12 or later, because it uses the `main` branch of `nvim-treesitter`. Fedora and Arch ship it, so the script installs their package. Debian and Ubuntu repos ship older versions (as of November 2026: 0.11.6 on Ubuntu 26.04, 0.10.4 on Debian 13), so on those the script installs the latest official release from GitHub into `/opt/nvim`, linked from `/usr/local/bin/nvim`. apt doesn't update that copy.

Besides the plugins and treesitter parsers, the script installs the Mason packages in its `MASON_PACKAGES` list: the language servers, formatters and linters this config uses. Install any other Mason tool by hand with `:Mason`.

The script also installs the OpenCode CLI if it's missing and links its config for `opencode.nvim`. OpenCode reads `ANTHROPIC_API_KEY` from the environment, so keep the key in `~/.env.zsh`.

`nvim/.config/nvim/lua/` is organized by topic:

- `config/`: `options.lua`, `keymaps.lua` (non-plugin keymaps) and `lazy.lua` (lazy.nvim setup)
- `plugins/`: one file per topic, with each plugin's keymaps in its spec
  - `colorscheme`, `ui`, `navigation`, `editing`, `git`, `completion`, `treesitter`, `lsp`, `formatting`, `linting`, `tools`
