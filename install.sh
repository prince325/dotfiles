#!/bin/bash
set -e

echo "==> AwesomeWM Rice Installer"
echo "==> User: $(whoami) | $(uname -r)"
echo ""

# ── 1. Install dependencies ─────────────────────────────────────────────
echo "==> Installing packages..."
sudo pacman -Syu --noconfirm
sudo pacman -S --noconfirm \
    xorg xorg-xinit lightdm lightdm-slick-greeter \
    kitty tmux btop rofi feh maim imagemagick \
    pipewire pipewire-alsa pipewire-pulse alsa-utils \
    brightnessctl playerctl mpd mpc ncmpcpp \
    fastfetch ttf-roboto papirus-icon-theme \
    blueman redshift xdotool xclip \
    noto-fonts-emoji

echo "==> Installing AUR packages..."
yay -S --noconfirm \
    awesome-git picom-git \
    i3lock-color \
    ttf-jetbrains-mono-nerd \
    ttf-material-icons-git \
    lxappearance-gtk3 \
    graphite-gtk-theme \
    slick-greeter \
    python-mutagen mpdris2

# ── 2. Copy dotfiles ────────────────────────────────────────────────────
echo "==> Copying dotfiles..."
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

cp -r "$DOTFILES/config/awesome"    ~/.config/awesome
cp -r "$DOTFILES/config/kitty"      ~/.config/kitty
cp -r "$DOTFILES/config/tmux"       ~/.config/tmux
cp -r "$DOTFILES/config/fastfetch"  ~/.config/fastfetch
cp -r "$DOTFILES/config/btop"       ~/.config/btop
cp -r "$DOTFILES/config/picom"      ~/.config/picom
cp -r "$DOTFILES/config/gtk-3.0"    ~/.config/gtk-3.0
cp -r "$DOTFILES/config/rofi"       ~/.config/rofi 2>/dev/null || true

# ── 3. Wallpaper ────────────────────────────────────────────────────────
echo "==> Setting up wallpaper..."
sudo cp "$DOTFILES/wallpaper/mountain.jpg" /usr/share/pixmaps/musk-wallpaper.jpg
sudo chmod 644 /usr/share/pixmaps/musk-wallpaper.jpg
mkdir -p ~/.config/awesome/theme/assets
cp "$DOTFILES/wallpaper/mountain.jpg" ~/.config/awesome/theme/assets/mountain-custom.jpg

# ── 4. LightDM ──────────────────────────────────────────────────────────
echo "==> Configuring LightDM..."
sudo cp "$DOTFILES/system/slick-greeter.conf" /etc/lightdm/slick-greeter.conf
sudo systemctl enable lightdm

# ── 5. Touchpad ─────────────────────────────────────────────────────────
echo "==> Configuring touchpad..."
sudo mkdir -p /etc/X11/xorg.conf.d
sudo cp "$DOTFILES/system/40-touchpad.conf" /etc/X11/xorg.conf.d/40-touchpad.conf

# ── 6. Emoji fontconfig ─────────────────────────────────────────────────
echo "==> Configuring emoji fonts..."
sudo cp "$DOTFILES/system/fonts-local.conf" /etc/fonts/local.conf
fc-cache -fv

# ── 7. GTK theme ────────────────────────────────────────────────────────
echo "==> Applying GTK theme..."
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'

# ── 8. Lock cache ───────────────────────────────────────────────────────
echo "==> Generating lockscreen cache..."
mkdir -p ~/.config/awesome/scripts
convert ~/.config/awesome/theme/assets/mountain-custom.jpg \
    -filter Gaussian -blur 0x18 -colorize 10,15,25 \
    ~/.config/awesome/scripts/lockscreen_cache.png
chmod +x ~/.config/awesome/scripts/lock.sh

# ── 9. Firefox userChrome ───────────────────────────────────────────────
echo "==> Checking Firefox profile..."
FFPROFILE=$(find ~/.mozilla/firefox -name "*.default-release" -type d 2>/dev/null | head -1)
if [ -n "$FFPROFILE" ]; then
    mkdir -p "$FFPROFILE/chrome"
    cp "$DOTFILES/config/firefox/userChrome.css" "$FFPROFILE/chrome/userChrome.css"
    echo "    Firefox profile: $FFPROFILE"
else
    echo "    No Firefox profile found — skipping"
fi

echo ""
echo "==> Done! Please reboot or log out and back in."
echo "    After login: add your OpenWeatherMap API key to:"
echo "    ~/.config/awesome/user_variables.lua"
