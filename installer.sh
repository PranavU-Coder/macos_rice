#!/bin/bash

# Style variables
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No color

# Parse arguments
FULL_INSTALL=false
if [ "$1" == "--full" ]; then
    FULL_INSTALL=true
    echo -e "${CYAN}${BOLD}Full installation mode enabled${NC}"
fi

# Root check
if [ "$EUID" -eq 0 ]; then 
    echo -e "${RED}[ERROR] Please do not run this script as root/sudo.${NC}"
    echo "The script will ask for sudo password when needed."
    exit 1
fi

echo -e "${BLUE}[INFO] Installing required packages and dependencies...${NC}"
sudo apt update
sudo apt install -y gcc git curl wget perl make cmake sassc wmctrl gnome-tweaks gnome-shell-extension-manager flatpak jq python3-pip pipx

echo ""
echo -e "${BLUE}[INFO] Downloading and installing Ulauncher...${NC}"
cd /tmp

ULAUNCHER_URL="https://github.com/Ulauncher/Ulauncher/releases/download/5.15.15/ulauncher_5.15.15_all.deb"
wget -q -O ulauncher.deb "$ULAUNCHER_URL"

sudo dpkg -i ulauncher.deb
sudo apt install -f -y
rm ulauncher.deb

echo ""
echo -e "${BLUE}[INFO] Installing Liquid Glass theme for Ulauncher...${NC}"

THEME_DIR="/tmp/ulauncher-liquid-glass"
rm -rf "$THEME_DIR" 
git clone -q "https://github.com/kayozxo/ulauncher-liquid-glass" "$THEME_DIR"

cd "$THEME_DIR"
bash install.sh

cd ~
rm -rf "$THEME_DIR"

echo -e "${GREEN}[OK] Ulauncher theme installed${NC}"

echo ""
echo -e "${BLUE}[INFO] Configuring Ulauncher settings...${NC}"

# Ensure config dir exists
mkdir -p "$HOME/.config/ulauncher"
ULAUNCHER_CONFIG="$HOME/.config/ulauncher/settings.json"

# Create minimal config if it doesn't exist
if [ ! -f "$ULAUNCHER_CONFIG" ]; then
    echo "{}" > "$ULAUNCHER_CONFIG"
fi

tmp=$(mktemp)
jq '."theme-name" = "liquid-glass-dark" | ."clear-input-on-hide" = true' "$ULAUNCHER_CONFIG" > "$tmp" && mv "$tmp" "$ULAUNCHER_CONFIG"

echo -e "${GREEN}[OK] Ulauncher configured${NC}"

echo ""
echo -e "${BLUE}[INFO] Configuring GNOME Multitasking settings...${NC}"
gsettings set org.gnome.desktop.interface enable-hot-corners true
gsettings set org.gnome.mutter edge-tiling true
gsettings set org.gnome.mutter experimental-features "[]"

# Ubuntu specific cleanup
if gsettings list-schemas | grep -q "org.gnome.mutter.ubuntu"; then
    gsettings set org.gnome.mutter.ubuntu tiling-popup false 2>/dev/null
    gsettings set org.gnome.mutter.ubuntu tile-groups false 2>/dev/null
fi

if gnome-extensions list | grep -q "ubuntu-dock@ubuntu.com"; then
    gnome-extensions disable ubuntu-dock@ubuntu.com
fi

echo -e "${GREEN}[OK] Multitasking configured${NC}"

echo ""
echo -e "${BLUE}[INFO] Installing GNOME Shell Extensions...${NC}"

declare -A extensions=(
    ["user-theme@gnome-shell-extensions.gcampax.github.com"]="https://extensions.gnome.org/extension/19/user-themes/"
    ["blur-my-shell@aunetx"]="https://extensions.gnome.org/extension/3193/blur-my-shell/"
    ["dash-to-dock@micxgx.gmail.com"]="https://extensions.gnome.org/extension/307/dash-to-dock/"
    ["space-bar@luchrioh"]="https://extensions.gnome.org/extension/5090/space-bar/"
    ["compiz-windows-effect@hermes83.github.com"]="https://extensions.gnome.org/extension/3210/compiz-windows-effect/"
    ["compiz-alike-magic-lamp-effect@hermes83.github.com"]="https://extensions.gnome.org/extension/3740/compiz-alike-magic-lamp-effect/"
    ["coverflowalttab@palatis.blogspot.com"]="https://extensions.gnome.org/extension/97/coverflow-alt-tab/"
)

if ! command -v gext &> /dev/null; then
    echo -e "${CYAN}[INFO] Installing gnome-extensions-cli...${NC}"
    pipx install gnome-extensions-cli || pip install --user gnome-extensions-cli --break-system-packages
    export PATH="$HOME/.local/bin:$PATH"
    hash -r 2>/dev/null || true
fi

for ext_uuid in "${!extensions[@]}"; do
    echo -e "${YELLOW}[Installing] $ext_uuid${NC}"
    gext install "$ext_uuid" || echo -e "${RED}[WARN] Failed to install $ext_uuid${NC}"
    gnome-extensions enable "$ext_uuid" 2>/dev/null
done

echo -e "${GREEN}[OK] Extensions installed. Re-compiling schemas...${NC}"
sudo glib-compile-schemas /usr/share/glib-2.0/schemas/ 2>/dev/null

echo ""
echo -e "${BLUE}[INFO] Configuring Dash to Dock settings...${NC}"

sleep 2

DOCK_PATH="org.gnome.shell.extensions.dash-to-dock"
gsettings set $DOCK_PATH dock-position 'BOTTOM'
gsettings set $DOCK_PATH multi-monitor false
gsettings set $DOCK_PATH preferred-monitor -1
gsettings set $DOCK_PATH animate-show-apps true
gsettings set $DOCK_PATH animation-time 0.2
gsettings set $DOCK_PATH autohide true
gsettings set $DOCK_PATH intellihide true
gsettings set $DOCK_PATH intellihide-mode 'FOCUS_APPLICATION_WINDOWS'
gsettings set $DOCK_PATH dash-max-icon-size 48
gsettings set $DOCK_PATH icon-size-fixed false
gsettings set $DOCK_PATH custom-theme-shrink true
gsettings set $DOCK_PATH transparency-mode 'FIXED'
gsettings set $DOCK_PATH background-opacity 0.8
gsettings set $DOCK_PATH running-indicator-style 'DOTS'
gsettings set $DOCK_PATH notification-badge-style 'NONE'
gsettings set $DOCK_PATH show-trash true
gsettings set $DOCK_PATH show-mounts false
gsettings set $DOCK_PATH click-action 'MINIMIZE'
gsettings set $DOCK_PATH scroll-action 'CYCLE_WINDOWS'

echo -e "${GREEN}[OK] Dash to Dock configured${NC}"

echo ""
echo -e "${BLUE}[INFO] Installing MacTahoe Themes...${NC}"

# Icons
rm -rf /tmp/MacTahoe-icon-theme 
git clone -q "https://github.com/vinceliuice/MacTahoe-icon-theme" /tmp/MacTahoe-icon-theme
cd /tmp/MacTahoe-icon-theme && bash install.sh
echo -e "${GREEN}[OK] Icon Theme installed${NC}"

# GTK Theme & Wallpaper
rm -rf /tmp/MacTahoe-gtk-theme 
git clone -q "https://github.com/vinceliuice/MacTahoe-gtk-theme.git" --depth=1 /tmp/MacTahoe-gtk-theme

# Setup Wallpaper
INSTALLER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WALLPAPER_DEST="$HOME/Pictures/Wallpapers"
mkdir -p "$WALLPAPER_DEST"
WALLPAPER_PATH=""

if [ -f "$INSTALLER_DIR/assets/wallpaper.jpg" ]; then
    cp "$INSTALLER_DIR/assets/wallpaper.jpg" "$WALLPAPER_DEST/mactahoe-wallpaper.jpg"
    WALLPAPER_PATH="$WALLPAPER_DEST/mactahoe-wallpaper.jpg"
    echo -e "${GREEN}[OK] Local wallpaper found and copied.${NC}"
elif [ -d "/tmp/MacTahoe-gtk-theme/wallpaper" ]; then
    REPO_WALLPAPER=$(find /tmp/MacTahoe-gtk-theme/wallpaper -name "*.jpg" -o -name "*.png" | head -n 1)
    if [ -n "$REPO_WALLPAPER" ]; then
        cp "$REPO_WALLPAPER" "$WALLPAPER_DEST/mactahoe-wallpaper.jpg"
        WALLPAPER_PATH="$WALLPAPER_DEST/mactahoe-wallpaper.jpg"
        echo -e "${GREEN}[OK] Extracted wallpaper from MacTahoe theme repo.${NC}"
    fi
fi

# Ultimate Fallback
if [ -z "$WALLPAPER_PATH" ]; then
    echo -e "${YELLOW}[WARN] No local or theme wallpaper found. Downloading fallback...${NC}"
    wget -q -O "$WALLPAPER_DEST/mactahoe-wallpaper.jpg" "https://images.unsplash.com/photo-1493246507139-91e8fad9978e?q=80&w=2940&auto=format&fit=crop"
    WALLPAPER_PATH="$WALLPAPER_DEST/mactahoe-wallpaper.jpg"
fi

cd /tmp/MacTahoe-gtk-theme
./install.sh -n MacTahoe -t all -l --shell -i simple -h bigger --round

echo ""
echo -e "${CYAN}[INFO] Applying Tweaks...${NC}"

if [ -n "$WALLPAPER_PATH" ]; then
    sudo ./tweaks.sh -g -nd -b "$WALLPAPER_PATH"
fi

sudo ./tweaks.sh -f default -F

cd wallpaper/
sudo ./install-gnome-backgrounds.sh

cd ~

echo ""
echo -e "${CYAN}[INFO] Applying System Theme...${NC}"
gsettings set org.gnome.desktop.interface gtk-theme 'MacTahoe-Dark'
gsettings set org.gnome.desktop.wm.preferences theme 'MacTahoe-Dark'
gsettings set org.gnome.desktop.interface icon-theme 'MacTahoe'
gsettings set org.gnome.desktop.interface cursor-theme 'MacTahoe-dark'
gsettings set org.gnome.shell.extensions.user-theme name 'MacTahoe-Dark'

if [ -n "$WALLPAPER_PATH" ]; then
    gsettings set org.gnome.desktop.background picture-uri "file://$WALLPAPER_PATH"
    gsettings set org.gnome.desktop.background picture-uri-dark "file://$WALLPAPER_PATH"
fi

echo -e "${GREEN}[OK] Themes Applied${NC}"

echo ""
echo -e "${BLUE}[INFO] Configuring Flatpak overrides...${NC}"
sudo flatpak override --filesystem=xdg-config/gtk-3.0
sudo flatpak override --filesystem=xdg-config/gtk-4.0
echo -e "${GREEN}[OK] Flatpak configured${NC}"

if [ "$FULL_INSTALL" = true ]; then
    echo ""
    echo -e "${BLUE}[INFO] Configuring Blur My Shell...${NC}"
    sleep 2
    
    BMS_PATH="org.gnome.shell.extensions.blur-my-shell"
    gsettings set $BMS_PATH.applications blur true
    gsettings set $BMS_PATH.applications sigma 20
    gsettings set $BMS_PATH.applications brightness 1.00
    gsettings set $BMS_PATH.applications opacity 215
    gsettings set $BMS_PATH.applications enable-all true
    gsettings set $BMS_PATH.applications blur-on-overview false
    gsettings set $BMS_PATH.panel blur true
    gsettings set $BMS_PATH.panel static-blur true
    gsettings set $BMS_PATH.panel unblur-in-overview false
    gsettings set $BMS_PATH.overview blur false
    gsettings set $BMS_PATH.dash-to-dock blur false
    
    echo -e "${GREEN}[OK] Blur My Shell configured${NC}"
else
    echo ""
    echo -e "${YELLOW}[INFO] Skipping Blur My Shell configuration (use --full flag to enable)${NC}"
fi

echo ""
echo -e "${BLUE}[INFO] Setting up Shortcuts...${NC}"

KEYBIND_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['$KEYBIND_PATH']"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$KEYBIND_PATH name 'Ulauncher'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$KEYBIND_PATH command 'ulauncher-toggle'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$KEYBIND_PATH binding '<Super>space'

echo -e "${GREEN}[OK] Keyboard shortcuts configured${NC}"

echo ""
echo -e "${GREEN}${BOLD}================================================${NC}"
echo -e "${GREEN}${BOLD}  Installation Complete!${NC}"
echo -e "${GREEN}  Theme: MacTahoe-Dark${NC}"
echo -e "${GREEN}  Icons: MacTahoe${NC}"
echo -e "${GREEN}  Cursor: MacTahoe-dark${NC}"
echo -e "${GREEN}  Ulauncher: Super + Space${NC}"
if [ "$FULL_INSTALL" = true ]; then
    echo -e "${GREEN}  Blur Effects: Enabled${NC}"
fi
echo -e "${GREEN}  ${NC}"
echo -e "${GREEN}  Thank you for choosing to install this script, any additional changes can be made using tweaks and gnome-extensions${NC}"
echo -e "${GREEN}  Please log out and back in for all changes${NC}"
echo -e "${GREEN}  to take effect.${NC}"
echo -e "${GREEN}${BOLD}================================================${NC}"
