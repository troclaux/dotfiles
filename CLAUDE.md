# CLAUDE.md

Dotfiles for Fedora, Ubuntu/Debian and Arch. Each top-level folder is a GNU Stow package, except `bin`, `scripts`, `prompts` and `tutorials`; `setup_workstation.sh` sets up a new machine and `test_setup.sh` tests it in a container.

## Keep the setup script in sync with the configs

`setup_workstation.sh` must always install exactly what the configs and scripts use. Every change to a config, keybinding or script must be reflected in it, in the same change:

- **Added a program** (a keybinding, `exec`, waybar module or `bin/`/`scripts/` script now calls it): add its package to the matching section of `setup_workstation.sh` (for example `--sway` for anything the sway, waybar or fuzzel configs use).
- **Removed or replaced a program**: remove its package from `setup_workstation.sh`, unless something else still uses it. Search the repo for other uses before removing.
- **Added or removed a config folder (Stow package)**: update the `stow` and `backup_if_present` lines.
- **Package names differ per distro**: install a package in the shared `install_pkgs` list only if it has the same name on apt, dnf and pacman. Otherwise add it to each branch of the `case "$PKG_MGR"` block, with a comment if it's missing on a distro (AUR-only, needs a COPR, ...). Check the real names, for example with `dnf repoquery`, or `apt-cache policy` / `pacman -Si` inside the `test_setup.sh` container images.
- **Update `README.md`** when what an option installs, or the Stow package table, changes.

## Testing

Run `./test_setup.sh <fedora|ubuntu|debian|arch> [options]`, for example `./test_setup.sh fedora --sway`, for each distro the change affects. It checks that installing works and that a second run changes nothing.

Check the sway config with `sway -C -c sway/.config/sway/config`.

## Docs

- `tutorials/sway.md`: sway keybindings and commands. Update it when a sway keybinding changes.
- `tutorials/neovim.md`: Neovim keybindings and commands. Update it when a Neovim keybinding or plugin changes.
- `tutorials/tmux.md`: tmux keybindings and commands. Update it when a tmux keybinding or a `bin/tmux-*` script changes.
