#!/bin/bash
#
# Sets up a fresh Fedora, Ubuntu/Debian or Arch-based workstation.
#
# Always sets up: base packages, zsh with Oh My Zsh (as the login shell), tmux,
# gitconfig, gtk, the JetBrainsMono Nerd Font, the helper scripts under bin/, mise with the tools in its
# config (Node, npm packages) and Neovim (if not set up yet, see scripts/reinstall_nvim.sh).
#
# Safe to re-run. Existing dotfiles that would be overwritten are backed up
# with a timestamp suffix instead of being deleted outright.
#
# Usage: ./setup_workstation.sh [--kitty] [--sway] [--steam] [--extras] [--flatpaks] [--dev] [--all] | [--nvim-only] | [-i]
#   --kitty           install kitty and link its config
#   --sway            install sway and its tools, and link their configs
#   --steam           install Steam (adds RPM Fusion on Fedora, multilib on Arch)
#   --extras          install optional CLI tools (go, bat, btop, ffmpeg, ...)
#   --flatpaks        install Flatpak, Flathub and desktop apps (browsers, Discord, GIMP, ...)
#   --dev             install VS Code, Docker Engine and rustup
#   --all             all of the above
#   --nvim-only       only install Neovim and mise's tools (Mason needs npm)
#   -i, --interactive ask which of the options above to install

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"

usage() { sed -n '12,22s/^# \{0,1\}//p' "$0"; }

WITH_KITTY=false
WITH_SWAY=false
WITH_STEAM=false
WITH_EXTRAS=false
WITH_FLATPAKS=false
WITH_DEV=false
NVIM_ONLY=false
INTERACTIVE=false
for arg in "$@"; do
	case "$arg" in
	--kitty) WITH_KITTY=true ;;
	--sway) WITH_SWAY=true ;;
	--steam) WITH_STEAM=true ;;
	--extras) WITH_EXTRAS=true ;;
	--flatpaks) WITH_FLATPAKS=true ;;
	--dev) WITH_DEV=true ;;
	--all) WITH_KITTY=true WITH_SWAY=true WITH_STEAM=true WITH_EXTRAS=true WITH_FLATPAKS=true WITH_DEV=true ;;
	--nvim-only) NVIM_ONLY=true ;;
	-i | --interactive) INTERACTIVE=true ;;
	-h | --help) usage && exit 0 ;;
	*) echo "Unknown option: $arg" >&2 && usage >&2 && exit 1 ;;
	esac
done
if { $NVIM_ONLY || $INTERACTIVE; } && [ $# -gt 1 ]; then
	echo "--nvim-only and --interactive can't be combined with other options" >&2
	exit 1
fi

if $INTERACTIVE; then
	ask() {
		local reply
		read -r -p "$1 [y/N] " reply
		[[ $reply == [Yy]* ]]
	}
	echo "The base setup (CLI tools, zsh, tmux, git, fonts, Node, Neovim) is always installed."
	if ask "Install kitty?"; then WITH_KITTY=true; fi
	if ask "Install sway and its desktop tools?"; then WITH_SWAY=true; fi
	if ask "Install Steam?"; then WITH_STEAM=true; fi
	if ask "Install extra CLI tools (go, bat, btop, ffmpeg, ...)?"; then WITH_EXTRAS=true; fi
	if ask "Install Flatpak apps (browsers, Discord, GIMP, ...)?"; then WITH_FLATPAKS=true; fi
	if ask "Install dev tools (VS Code, Docker, rustup)?"; then WITH_DEV=true; fi
fi

log() { printf '\n\033[1;32m==>\033[0m %s\n' "$1"; }

# Progress: each section calls step, which prints a bar like
# [########------------] 3/8 Setting up zsh (1m05s elapsed)
TOTAL_STEPS=6 # base packages, zsh, configs, font, helper scripts, Node and Neovim
for enabled in $WITH_KITTY $WITH_SWAY $WITH_STEAM $WITH_EXTRAS $WITH_FLATPAKS $WITH_DEV; do
	if $enabled; then TOTAL_STEPS=$((TOTAL_STEPS + 1)); fi
done
if $NVIM_ONLY; then TOTAL_STEPS=2; fi
STEP=0
step() {
	STEP=$((STEP + 1))
	local bar
	printf -v bar '%*s' $((STEP * 20 / TOTAL_STEPS)) ''
	printf -v bar '%-20s' "${bar// /#}"
	printf '\n\033[1;34m[%s] %d/%d %s\033[0m (%dm%02ds elapsed)\n' \
		"${bar// /-}" "$STEP" "$TOTAL_STEPS" "$1" $((SECONDS / 60)) $((SECONDS % 60))
}

# Ask for the sudo password once, then keep refreshing sudo's timestamp in the
# background so long steps don't make it expire and ask again.
sudo -v
while true; do
	sudo -n true
	sleep 60
	kill -0 "$$" 2>/dev/null || exit
done 2>/dev/null &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

if command -v apt-get >/dev/null 2>&1; then
	PKG_MGR=apt
elif command -v dnf >/dev/null 2>&1; then
	PKG_MGR=dnf
elif command -v pacman >/dev/null 2>&1; then
	PKG_MGR=pacman
else
	echo "Unsupported distro: no apt-get, dnf or pacman found." >&2
	exit 1
fi

install_pkgs() {
	log "Installing: $*"
	case "$PKG_MGR" in
	apt) sudo apt-get install -y "$@" ;;
	dnf) sudo dnf install -y "$@" ;;
	pacman) sudo pacman -S --needed --noconfirm "$@" ;;
	esac
}

# Back up a real file/dir before we replace it with a symlink. No-op if the
# path doesn't exist or is already a symlink (i.e. already set up).
backup_if_present() {
	local path="$1"
	if [ -e "$path" ] && [ ! -L "$path" ]; then
		log "Backing up existing $path -> $path$BACKUP_SUFFIX"
		mv "$path" "$path$BACKUP_SUFFIX"
	elif [ -L "$path" ]; then
		rm -f "$path"
	fi
}

setup_node_and_nvim() {
	# Node first: Mason needs npm to install some language servers.
	# Runs every time, so tools added to the mise config get installed.
	log "Installing mise, Node and the npm packages in its config"
	# Node's binary links against libatomic, which minimal installs can lack
	# (Arch ships it in gcc-libs, which is always installed)
	case "$PKG_MGR" in
	apt) install_pkgs libatomic1 ;;
	dnf) install_pkgs libatomic ;;
	esac
	backup_if_present "$HOME/.config/mise/config.toml"
	# no folding: mise writes other files to this folder, which must stay out of the repo
	(cd "$DOTFILES_DIR" && stow --no-folding mise)
	"$DOTFILES_DIR/scripts/install_node.sh"

	# Neovim last: it exits non-zero on distros that don't ship a new enough version.
	# reinstall_nvim.sh wipes and reinstalls everything, so only run it once.
	if [ -L "$HOME/.config/nvim" ] && command -v nvim >/dev/null 2>&1; then
		log "Neovim already set up, skipping (run scripts/reinstall_nvim.sh for a clean reinstall)"
		# exits 0 when the version is too old (has() returns 0)
		if nvim --clean --headless +'lua os.exit(vim.fn.has("nvim-0.12"))' +q; then
			printf '\033[1;33m[!] %s is older than 0.12: nvim-treesitter (main branch) needs 0.12, so plugins are not installed. Run scripts/reinstall_nvim.sh to install a newer version.\033[0m\n' \
				"$(nvim --version | head -n 1)" >&2
		fi
	else
		log "Installing Neovim"
		"$DOTFILES_DIR/scripts/reinstall_nvim.sh"
	fi
}

# without an existing ~/.config, stow would symlink the whole directory
mkdir -p "$HOME/.config"

# ---------------------------------------------------------------------------
# Base packages
# ---------------------------------------------------------------------------

step "Base packages"
log "Updating package cache"
case "$PKG_MGR" in
apt) sudo apt-get update ;;
dnf) sudo dnf makecache ;;
# a sync without an upgrade (-Sy) would risk a partial upgrade on Arch
pacman) sudo pacman -Syu --noconfirm ;;
esac

if $NVIM_ONLY; then
	# install_node.sh needs curl, and linking the mise config needs stow
	install_pkgs curl stow
	step "Node and Neovim"
	setup_node_and_nvim
	log "Done."
	exit 0
fi

# gh: .gitconfig's credential helper for GitHub; tree and xdg-utils: .zshrc and bin/ scripts
install_pkgs git xclip wl-clipboard unzip curl wget tmux fzf stow fontconfig zoxide git-delta tree xdg-utils
case "$PKG_MGR" in
pacman) install_pkgs procps-ng fd github-cli ;;
*) install_pkgs procps fd-find gh ;;
esac
# Debian and Ubuntu name the binary fdfind; .zshrc and bin/ scripts call fd
if [ "$PKG_MGR" = apt ]; then
	sudo ln -sfn "$(command -v fdfind)" /usr/local/bin/fd
fi

# ---------------------------------------------------------------------------
# zsh
# ---------------------------------------------------------------------------

step "zsh"
log "Setting up zsh"
case "$PKG_MGR" in
apt) install_pkgs zsh passwd trash-cli ;;
# util-linux: chsh (Debian and Ubuntu have it in passwd)
*) install_pkgs zsh which trash-cli util-linux ;;
esac

backup_if_present "$HOME/.zshrc"
(cd "$DOTFILES_DIR" && stow zsh)

# make zsh the login shell (terminals other than kitty, SSH, the TTY)
case "$(getent passwd "$(id -un)" | cut -d: -f7)" in
*/zsh) ;;
*)
	log "Making zsh the login shell"
	sudo chsh -s "$(command -v zsh)" "$(id -un)"
	;;
esac

# after stow: KEEP_ZSHRC stops the installer from replacing the linked .zshrc
if [ ! -d "$HOME/.oh-my-zsh" ]; then
	log "Installing Oh My Zsh"
	RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
		"$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
for plugin in zsh-syntax-highlighting zsh-autosuggestions; do
	if [ ! -d "$HOME/.oh-my-zsh/custom/plugins/$plugin" ]; then
		git clone --depth 1 "https://github.com/zsh-users/$plugin" "$HOME/.oh-my-zsh/custom/plugins/$plugin"
	fi
done

# ---------------------------------------------------------------------------
# tmux, gitconfig, gtk
# ---------------------------------------------------------------------------

step "tmux, gitconfig and gtk"
log "Setting up tmux config"
backup_if_present "$HOME/.tmux.conf"
(cd "$DOTFILES_DIR" && stow tmux)

log "Setting up gitconfig"
backup_if_present "$HOME/.gitconfig"
backup_if_present "$HOME/.config/git/allowed_signers"
# no folding: ~/.config/git also holds files that must stay out of the repo
(cd "$DOTFILES_DIR" && stow --no-folding gitconfig)

log "Setting up gtk.css"
backup_if_present "$HOME/.config/gtk-3.0/gtk.css"
# no folding: GTK writes other files to this folder, which must stay out of the repo
(cd "$DOTFILES_DIR" && stow --no-folding gtk)

# ---------------------------------------------------------------------------
# JetBrainsMono Nerd Font (kitty uses it)
# ---------------------------------------------------------------------------

step "JetBrainsMono Nerd Font"
# not grep -q: exiting early would make fc-list fail with SIGPIPE under pipefail
if ! fc-list | grep "JetBrainsMono Nerd Font" >/dev/null; then
	log "Installing JetBrainsMono Nerd Font"
	tmp="$(mktemp -d)"
	curl -fsSLo "$tmp/font.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
	sudo mkdir -p /usr/local/share/fonts/JetBrainsMono
	sudo unzip -oq "$tmp/font.zip" -d /usr/local/share/fonts/JetBrainsMono
	rm -rf "$tmp"
	sudo fc-cache -f
fi

# ---------------------------------------------------------------------------
# Helper scripts -> /usr/local/bin
# ---------------------------------------------------------------------------

step "Helper scripts"
log "Symlinking helper scripts into /usr/local/bin"
sudo mkdir -p /usr/local/bin
# all of them: the sway config calls its scripts by name, so it works wherever the repo is
for script in "$DOTFILES_DIR"/bin/*; do
	sudo ln -sfn "$script" "/usr/local/bin/$(basename "$script")"
done

# ---------------------------------------------------------------------------
# Optional: kitty
# ---------------------------------------------------------------------------

if $WITH_KITTY; then
	step "kitty"
	log "Setting up kitty"
	install_pkgs kitty
	backup_if_present "$HOME/.config/kitty"
	(cd "$DOTFILES_DIR" && stow kitty)
fi

# ---------------------------------------------------------------------------
# Optional: sway
# ---------------------------------------------------------------------------

if $WITH_SWAY; then
	step "sway"
	# Sway becomes an extra session in the login screen's session menu. No display
	# manager is installed or enabled and the default session isn't changed.
	log "Setting up sway"
	# portals: screen sharing and file pickers; gnome-keyring: saved passwords;
	# wireplumber: wpctl; grim and slurp: grimshot's capture and area selection;
	# jq: bin/sway_best_modes.sh, bin/couch_mode.sh, bin/change_display_configuration.sh and bin/dunst_focus.sh read sway's info with it;
	# xdg-user-dirs: the screenshot bindings find the Pictures folder with xdg-user-dir;
	# gnome-control-center: clicking waybar's network module opens its Wi-Fi panel
	install_pkgs sway swaylock swayidle swaybg waybar fuzzel wdisplays wlr-randr \
		pavucontrol playerctl dunst wtype blueman network-manager-applet cliphist \
		grim slurp wireplumber gnome-keyring xdg-desktop-portal-wlr xdg-desktop-portal-gtk jq \
		xdg-user-dirs flameshot gnome-control-center
	# lxpolkit: password prompt for apps that need admin rights;
	# python3-evdev: bin/controller_volume.py reads the controllers with it;
	# Qt's Wayland plugin: without it flameshot runs through XWayland, and the sway window
	# rule for its overlay (app_id) doesn't match. No distro makes flameshot depend on it
	case "$PKG_MGR" in
	apt)
		# qtwayland5: Debian's flameshot uses Qt 5; qt6-wayland: Ubuntu's uses Qt 6
		install_pkgs grimshot xwayland lxpolkit swayosd fonts-font-awesome python3-evdev \
			qt6-wayland qtwayland5
		# gamescope (Steam couch mode, Super+g) is in Ubuntu but not in Debian
		# madison only lists installable versions (show also succeeds for a referenced-only package)
		if [ -n "$(apt-cache madison gamescope)" ]; then
			install_pkgs gamescope
		fi
		;;
	dnf)
		# swayosd isn't in Fedora's repos, so use its author's COPR
		fedora_version="$(rpm -E %fedora)"
		sudo curl -fsSL -o /etc/yum.repos.d/_copr:copr.fedorainfracloud.org:erikreider:swayosd.repo \
			"https://copr.fedorainfracloud.org/coprs/erikreider/swayosd/repo/fedora-$fedora_version/erikreider-swayosd-fedora-$fedora_version.repo"
		# sway-systemd: passes the session's environment to the portals (screen sharing)
		install_pkgs grimshot xorg-x11-server-Xwayland lxpolkit swayosd sway-systemd \
			fontawesome-fonts-all wshowkeys gamescope python3-evdev qt6-qtwayland
		;;
	pacman)
		# lxsession provides lxpolkit; wshowkeys is only in the AUR
		install_pkgs sway-contrib xorg-xwayland lxsession swayosd ttf-font-awesome gamescope python-evdev \
			qt6-wayland
		;;
	esac

	for pkg in sway waybar fuzzel dunst; do
		backup_if_present "$HOME/.config/$pkg"
	done
	(cd "$DOTFILES_DIR" && stow sway waybar fuzzel dunst)
fi

# ---------------------------------------------------------------------------
# Optional: Steam (sway's couch mode, Super+g, runs it)
# ---------------------------------------------------------------------------

if $WITH_STEAM; then
	step "Steam"
	log "Setting up Steam"
	case "$PKG_MGR" in
	apt)
		# Valve's package works on Debian and Ubuntu; Steam needs 32-bit libraries
		sudo dpkg --add-architecture i386
		if ! dpkg -s steam-launcher >/dev/null 2>&1; then
			tmp="$(mktemp -d)"
			curl -fsSLo "$tmp/steam.deb" https://cdn.fastly.steamstatic.com/client/installer/steam.deb
			sudo apt-get update
			install_pkgs "$tmp/steam.deb"
			rm -rf "$tmp"
		fi
		# the 32-bit libraries come from Valve's repo, which steam.deb adds
		sudo apt-get update
		install_pkgs steam-libs-amd64 steam-libs-i386
		;;
	dnf)
		# Steam is in RPM Fusion's nonfree repo
		fedora_version="$(rpm -E %fedora)"
		install_pkgs \
			"https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$fedora_version.noarch.rpm" \
			"https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$fedora_version.noarch.rpm"
		install_pkgs steam
		# Steam's 32-bit libraries can upgrade libzstd past the zstd tool, which then
		# refuses to run and breaks tar
		sudo dnf upgrade -y zstd
		;;
	pacman)
		# Steam is in the multilib repo, which is off by default
		if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
			printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
			sudo pacman -Syu --noconfirm
		fi
		# pick the Vulkan driver, or --noconfirm would take the first provider
		if grep -qs 0x10de /sys/class/drm/card*/device/vendor; then
			install_pkgs nvidia-utils lib32-nvidia-utils
		else
			install_pkgs vulkan-radeon lib32-vulkan-radeon vulkan-intel lib32-vulkan-intel
		fi
		install_pkgs ttf-liberation steam
		;;
	esac
fi

# ---------------------------------------------------------------------------
# Optional: extra CLI tools
# ---------------------------------------------------------------------------

if $WITH_EXTRAS; then
	step "Extra CLI tools"
	log "Installing extra packages"
	install_pkgs bat htop btop gnome-tweaks ffmpeg yt-dlp rsync rclone openssl
	case "$PKG_MGR" in
	apt) install_pkgs golang tealdeer ;;
	dnf) install_pkgs go xkill tldr ;;
	pacman) install_pkgs go xorg-xkill tldr ;;
	esac
fi

# ---------------------------------------------------------------------------
# Optional: Flatpak apps
# ---------------------------------------------------------------------------

if $WITH_FLATPAKS; then
	step "Flatpak apps"
	log "Installing Flatpak apps"
	install_pkgs flatpak
	sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
	sudo flatpak install -y --noninteractive flathub \
		org.telegram.desktop \
		org.videolan.VLC \
		com.brave.Browser \
		com.google.Chrome \
		com.bitwarden.desktop \
		com.discordapp.Discord \
		com.jgraph.drawio.desktop \
		com.mattjakeman.ExtensionManager \
		com.github.tchx84.Flatseal \
		com.obsproject.Studio \
		org.kde.okular \
		org.gnome.Extensions \
		org.qbittorrent.qBittorrent \
		com.getpostman.Postman \
		org.gimp.GIMP \
		it.mijorus.gearlever \
		it.mijorus.smile \
		io.github.nozwock.Packet
	# not installed: md.obsidian.Obsidian org.audacityteam.Audacity io.github.nokse22.asciidraw
fi

# ---------------------------------------------------------------------------
# Optional: dev tools (VS Code, Docker Engine, rustup)
# ---------------------------------------------------------------------------

if $WITH_DEV; then
	step "Dev tools"
	log "Setting up VS Code"
	case "$PKG_MGR" in
	apt)
		install_pkgs gpg
		curl -fsSL https://packages.microsoft.com/keys/microsoft.asc |
			sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg
		printf '%s\n' "Types: deb" "URIs: https://packages.microsoft.com/repos/code" "Suites: stable" \
			"Components: main" "Architectures: amd64,arm64,armhf" "Signed-By: /usr/share/keyrings/microsoft.gpg" |
			sudo tee /etc/apt/sources.list.d/vscode.sources >/dev/null
		sudo apt-get update
		install_pkgs code
		;;
	dnf)
		sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
		printf '%s\n' "[code]" "name=Visual Studio Code" "baseurl=https://packages.microsoft.com/yumrepos/vscode" \
			"enabled=1" "gpgcheck=1" "gpgkey=https://packages.microsoft.com/keys/microsoft.asc" |
			sudo tee /etc/yum.repos.d/vscode.repo >/dev/null
		install_pkgs code
		;;
	pacman)
		# Microsoft's build is only in the AUR; this is the open-source build
		install_pkgs code
		;;
	esac

	log "Setting up Docker Engine"
	case "$PKG_MGR" in
	apt)
		# Ubuntu derivatives (Mint, Pop!_OS) set UBUNTU_CODENAME
		. /etc/os-release
		if [ -n "${UBUNTU_CODENAME:-}" ]; then
			DOCKER_DISTRO=ubuntu DOCKER_SUITE="$UBUNTU_CODENAME"
		else
			DOCKER_DISTRO=debian DOCKER_SUITE="$VERSION_CODENAME"
		fi
		sudo install -m 0755 -d /etc/apt/keyrings
		sudo curl -fsSL "https://download.docker.com/linux/$DOCKER_DISTRO/gpg" -o /etc/apt/keyrings/docker.asc
		printf '%s\n' "Types: deb" "URIs: https://download.docker.com/linux/$DOCKER_DISTRO" "Suites: $DOCKER_SUITE" \
			"Components: stable" "Signed-By: /etc/apt/keyrings/docker.asc" |
			sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null
		sudo apt-get update
		install_pkgs docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
		;;
	dnf)
		sudo curl -fsSL https://download.docker.com/linux/fedora/docker-ce.repo -o /etc/yum.repos.d/docker-ce.repo
		install_pkgs docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
		;;
	pacman)
		install_pkgs docker docker-compose docker-buildx
		;;
	esac
	# no systemd in containers, where this script gets tested
	if [ -d /run/systemd/system ]; then
		sudo systemctl enable --now docker
	fi
	# takes effect at next login
	sudo usermod -aG docker "$(id -un)"

	if [ ! -x "$HOME/.cargo/bin/rustup" ]; then
		log "Installing rustup"
		# .zshrc already adds ~/.cargo/bin to PATH
		curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path
	fi
fi

# ---------------------------------------------------------------------------
# Node and Neovim
# ---------------------------------------------------------------------------

step "Node and Neovim"
setup_node_and_nvim

log "Done. Restart your shell (or run 'exec zsh')."
