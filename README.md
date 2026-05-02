# musk's AwesomeWM Rice

> Dark atmospheric desktop setup on Arch Linux using the yoru AwesomeWM framework.
> Steel blue palette, mountain wallpaper, transparent apps, floating pill bar.

![AwesomeWM Rice](preview.png)

## Stack
- **WM:** AwesomeWM (awesome-git)
- **Framework:** yoru by rxyhn
- **Terminal:** Kitty + Tmux
- **Compositor:** picom-git (dual_kawase blur)
- **Launcher:** Rofi
- **Shell:** Bash + Fastfetch
- **GTK Theme:** Adwaita-dark + Papirus-Dark icons
- **Font:** JetBrainsMono Nerd Font

## Features
- Floating centered pill top bar
- Glowing steel blue tag switcher
- CPU sparkline widget (click to open btop)
- Power menu popup (lock/sleep/hibernate/reboot/shutdown)
- i3lock-color lockscreen with blurred wallpaper
- Fully transparent windows, titlebars, panels
- Floating notification + info panels
- Mountain wallpaper

## Install

> Tested on Arch Linux with yay installed.

```bash
git clone https://github.com/musk/dotfiles.git ~/dotfiles
cd ~/dotfiles
bash install.sh
```

## Manual Steps After Install
- Add your OpenWeatherMap API key to `~/.config/awesome/user_variables.lua`
- Run `bash ~/.config/awesome/scripts/lock.sh` once to generate lock cache
- Log out and back in for LightDM wallpaper to apply
