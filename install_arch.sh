#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Check if running on Arch Linux
if [ ! -f /etc/arch-release ]; then
    error "This script is designed for Arch Linux"
fi

info "Starting dotfiles installation..."

# Steps that fail without stopping the script are collected here and reported
# at the end, so a partial install can't pass for a finished one.
FAILURES=()

# Core packages
PACKAGES=(
    # Build tools: makepkg (for yay and every AUR package) needs these
    base-devel
    # Window manager & display
    hyprland
    hyprpaper
    hyprlock
    hypridle
    brightnessctl
    asciiquarium
    waybar
    xorg-xwayland
    xdg-desktop-portal-hyprland
    polkit-gnome

    # Terminal & shell
    foot
    starship
    bash-completion
    zsh
    zsh-autosuggestions
    zsh-syntax-highlighting

    # Audio
    pipewire
    pipewire-pulse
    wireplumber
    pavucontrol
    cava

    # Media
    mpv
    imv
    zathura
    zathura-pdf-mupdf

    # File manager
    thunar
    mc
    yazi
    direnv         # per-folder environments (.envrc)

    # Bluetooth
    blueman

    # Communication
    deltachat-desktop

    # Utilities
    stow
    # rofi 2.0 supports Wayland natively; rofi-wayland no longer exists.
    rofi
    chafa
    glow
    wl-clipboard
    cliphist
    mako
    libnotify
    grim
    slurp
    satty
    wf-recorder
    btop
    tmux
    fzf
    zoxide
    bat
    eza
    tldr
    fastfetch
    duf
    git-delta
    procs

    # Development
    neovim
    git
    openssh
    ripgrep
    fd
    clang          # also provides clangd
    gdb
    gdb-dashboard
    code
    meld

    # LaTeX (beamer for presentations)
    texlive-basic
    texlive-bin
    texlive-latexrecommended
    texlive-latexextra
    texlive-fontsrecommended
    texlive-pictures

    # Fonts
    ttf-jetbrains-mono-nerd
    ttf-nerd-fonts-symbols
    noto-fonts-cjk
    noto-fonts-emoji

    # Themes
    papirus-icon-theme
)

info "Installing packages..."
# One pacman call for everything: a single unknown name fails the whole call,
# so it is recorded rather than allowed to stop the script under `set -e`
# before anything is linked. Check names with `pacman -Si <name>`.
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}" \
    || FAILURES+=("pacman -S failed -- check the PACKAGES names with pacman -Si")

# AUR packages (requires yay)
AUR_PACKAGES=(
    discord_arch_electron
    google-chrome
    slack-desktop
    zoom
    p4
    p4v
    wlogout
    nordic-theme-git
    nordzy-cursors
    codelldb  # C++ debugger for nvim-dap
)

# Install yay if not present
if ! command -v yay &> /dev/null; then
    info "Installing yay (AUR helper)..."
    # makepkg needs base-devel; it is in PACKAGES above.
    if git clone https://aur.archlinux.org/yay.git /tmp/yay \
        && (cd /tmp/yay && makepkg -si --noconfirm); then
        :
    else
        FAILURES+=("yay (AUR helper) failed to build -- AUR packages skipped")
    fi
    rm -rf /tmp/yay
fi

if command -v yay &> /dev/null; then
    info "Installing AUR packages..."
    yay -S --needed --noconfirm "${AUR_PACKAGES[@]}" \
        || FAILURES+=("yay -S failed for one or more AUR packages")
fi

# Determine dotfiles location
DOTFILES_DIR="${HOME}/dotfiles"

# If we're running from inside the dotfiles repo
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "${SCRIPT_DIR}/.git/config" ]; then
    DOTFILES_DIR="$SCRIPT_DIR"
    info "Running from dotfiles directory: $DOTFILES_DIR"
else
    # Clone if not exists
    if [ ! -d "$DOTFILES_DIR" ]; then
        info "Cloning dotfiles repository..."
        git clone https://github.com/zrrbite/dotfiles.git "$DOTFILES_DIR"
    else
        info "Dotfiles directory exists, pulling latest..."
        cd "$DOTFILES_DIR" && git pull
    fi
fi

cd "$DOTFILES_DIR"

# Backup existing configs
BACKUP_DIR="${HOME}/.config-backup-$(date +%Y%m%d-%H%M%S)"
CONFIGS_TO_BACKUP=(
    ~/.config/foot
    ~/.config/hypr
    ~/.config/waybar
    ~/.config/rofi
    ~/.config/mako
    ~/.config/btop
    ~/.config/cava
    ~/.config/wlogout
    ~/.config/fastfetch
    ~/.config/gtk-3.0
    ~/.config/gtk-4.0
    ~/.gtkrc-2.0
    ~/.config/nvim
    ~/.config/starship.toml
    ~/.config/mimeapps.list
    ~/.gitconfig
    ~/.clang-format
    ~/.clang-tidy
    ~/.gdbinit
    ~/.zshrc
    ~/.zprofile
    ~/.tmux.conf
    ~/.git-hooks
    ~/.gitignore-global
    ~/.claude/CLAUDE.md
    ~/.claude/hooks
    ~/.local/share/wallpapers
)
# Folders an older run let stow link into the repo as a whole, so that apps
# wrote into the working tree (Claude Code's history, its synced skills): make
# them real folders again and move what the apps wrote back out.
"$DOTFILES_DIR/scripts/unfold.sh" "$HOME/.config" "$HOME/.config/fastfetch" "$HOME/.claude" "$HOME/.claude/skills" ||
    FAILURES+=("scripts/unfold.sh couldn't move everything back out of the repo (see above)")
# Never ~/.claude/skills as a whole: besides this repo's skills it holds
# Claude Code's synced skills and links from other repos. Only a skill named
# like one of the repo's is in the way. (Unlinked above, so these paths can't
# lead into the repo.)
for skill in "$DOTFILES_DIR"/claude/.claude/skills/*/; do
    CONFIGS_TO_BACKUP+=("$HOME/.claude/skills/$(basename "$skill")")
done

# git/.gitconfig carries no identity or credential helper; those live in
# ~/.gitconfig.local, which it includes last. Carry the existing ones over
# before ~/.gitconfig is backed up and replaced, so a machine keeps its own
# identity (a work laptop keeps its work email).
"$DOTFILES_DIR/scripts/seed-gitconfig-local.sh"

backup_needed=false
for config in "${CONFIGS_TO_BACKUP[@]}"; do
    if [ -e "$config" ] && [ ! -L "$config" ]; then
        backup_needed=true
        break
    fi
done

if [ "$backup_needed" = true ]; then
    info "Backing up existing configs to $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
    for config in "${CONFIGS_TO_BACKUP[@]}"; do
        if [ -e "$config" ] && [ ! -L "$config" ]; then
            # Only delete the original once the copy has succeeded; otherwise
            # leave it in place and let stow report the conflict.
            if cp -r "$config" "$BACKUP_DIR/"; then
                rm -rf "$config"
            else
                warn "  Backup of $config failed -- leaving it in place"
                FAILURES+=("backup of $config failed; it was left in place")
            fi
        fi
    done
fi

# Remove any existing symlinks that might conflict
for config in "${CONFIGS_TO_BACKUP[@]}"; do
    if [ -L "$config" ]; then
        rm "$config"
    fi
done

# Created before stow runs: a missing target directory gets "folded" into one
# symlink into the repo, and then Claude Code (~/.claude) or any app writing
# under ~/.config writes into the working tree. scripts/verify.sh checks this.
# fastfetch too: it is in the backup list above, so it is gone by now. And
# ~/.claude/skills, where Claude Code writes its synced skills.
mkdir -p "$HOME/.config" "$HOME/.config/fastfetch" "$HOME/.claude" "$HOME/.claude/skills"

# An explicit list rather than every directory: the repo also holds macOS
# packages (aerospace, sketchybar, autoraise, ghostty) and Windows ones
# (glazewm, zebar) that have no business in an Arch $HOME.
info "Stowing packages..."
# shellcheck source=scripts/packages.sh
source "$DOTFILES_DIR/scripts/packages.sh"
STOW_PACKAGES=("${PACKAGES_ARCH[@]}")
for pkg in "${STOW_PACKAGES[@]}"; do
    info "  Stowing $pkg..."
    # -t: the repo need not live at ~/dotfiles. stderr is left visible -- a
    # hidden conflict here means a config silently missing from $HOME.
    if ! stow -t "$HOME" -R "$pkg"; then
        warn "  Failed to stow $pkg"
        FAILURES+=("stow $pkg failed (see: stow -n -v -t ~ $pkg)")
    fi
done

# zsh as the login shell, oh-my-zsh, and retiring the old bash links. Shared
# with install_debian.sh.
"$DOTFILES_DIR/scripts/setup-zsh-linux.sh" \
    || FAILURES+=("setup-zsh-linux.sh: a zsh step failed (see its warnings above)")

# yazi plugins (git status column, Markdown preview) are declared in
# yazi/.config/yazi/package.toml but not committed; fetch them now that the
# config is linked.
if command -v ya >/dev/null 2>&1; then
    info "Installing yazi plugins..."
    ya pkg install || FAILURES+=("ya pkg install failed; yazi works, minus its plugins")
fi

# btop's Nord theme. btop rewrites its config on exit, so it isn't stowed; this
# sets the theme line once and leaves the file to btop. Runs after the config
# backup above, which moves an existing ~/.config/btop aside.
"$DOTFILES_DIR/scripts/seed-btop-config.sh" \
    || FAILURES+=("seed-btop-config.sh failed; btop keeps its default theme")

# tmux-resurrect: save/restore tmux sessions across reboots. Loaded by
# tmux/.tmux.conf if present; pinned to a release tag.
if [ ! -d "$HOME/.tmux/plugins/tmux-resurrect" ]; then
    info "Installing tmux-resurrect..."
    git clone -q --depth 1 --branch v4.0.0 \
        https://github.com/tmux-plugins/tmux-resurrect "$HOME/.tmux/plugins/tmux-resurrect" \
        || FAILURES+=("tmux-resurrect clone failed; tmux works without it")
fi
# tmux-continuum: auto-saves every 15 minutes and restores on tmux start.
if [ ! -d "$HOME/.tmux/plugins/tmux-continuum" ]; then
    info "Installing tmux-continuum..."
    git clone -q --depth 1 --branch v3.1.0 \
        https://github.com/tmux-plugins/tmux-continuum "$HOME/.tmux/plugins/tmux-continuum" \
        || FAILURES+=("tmux-continuum clone failed; saving stays manual (prefix Ctrl-s)")
fi

# Enable pipewire audio
info "Enabling audio services..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true


echo ""
info "Verifying..."
"$DOTFILES_DIR/scripts/verify.sh" --no-record || FAILURES+=("scripts/verify.sh reported failures (see above)")
echo ""
if [ "${#FAILURES[@]}" -gt 0 ]; then
    warn "Finished with ${#FAILURES[@]} problem(s):"
    for f in "${FAILURES[@]}"; do warn "  - $f"; done
else
    info "Installation complete!"
fi
echo ""
echo "Next steps:"
echo "  1. Reboot (or log out and back in)"
echo "  2. Log in on TTY1: zsh is your login shell, and it starts Hyprland"
echo ""
echo "Key bindings:"
echo "  Super + Q      - Open terminal (foot)"
echo "  Super + R      - App launcher (rofi)"
echo "  Super + C      - Close window"
echo "  Super + L      - Lock screen"
echo "  Super + Shift+V - Clipboard history"
echo "  Super + Shift+S - Screenshot region"
echo "  Super + F1     - Show all keybinds"
echo ""
echo "Check the result: $DOTFILES_DIR/scripts/verify.sh"

[ "${#FAILURES[@]}" -gt 0 ] && exit 1
exit 0
