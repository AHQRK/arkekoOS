# ArkekoOS

ArkekoOS is a visuals oriented, Arch-based OS built on the Hyprland compositor and Quickshell. It's designed around two core goals: visual customization and stability. This OS aims to be the best looking OS graphically, while maintaining stabibility. Its skin system is built primarily on QML, a UI language well suited to expressive, animated interfaces.

ArkekoOS is currently in development and is currently in alpha testing.

![ArkekoOS home screen](screenshots/home.png)

# Roadmap

- Context-based UI and settings, using Hyprland's built-in workspaces
- A built-in Microsoft Windows mode, mainly for running Windows apps (not for making the OS look like Windows)
- Smart floating windows
- A floating window mode
- A settings app
- An app for customizing skins

# Screenshots

![Login screen](screenshots/login.png)
![App launcher](screenshots/launcher.png)
![Window overview](screenshots/overview.png)
![Tiled windows](screenshots/tiling.png)
![Running apps](screenshots/preview.png)

# Design Priorities

**This OS is not built for performance.** It is made to be easy to navigate and customize.

# Themes

This is the main feature of this OS. If you see absolutely anything that bothers you visually, please try to theme it yourself, or suggest it as a feature and I'll try to implement it.

# Shortcuts

## Apps

| Keys | Action |
|---|---|
| SUPER + Q | Open terminal (kitty) |
| SUPER + C | Close active window |
| SUPER + M | Exit Hyprland |
| SUPER + E | Open file manager (Dolphin) |
| SUPER + R | Open app menu (rofi) |
| SUPER + K | Toggle on-screen key display (temporary) |

## ArkekoOS shell

| Keys | Action |
|---|---|
| Tap SUPER | Toggle Home screen |
| SUPER + Space | Open Launcher |
| SUPER + Tab, or SUPER + Ctrl (either order) | Open Overview |
| SUPER + Z | Hide active window |
| SUPER + X | Unhide window |
| SUPER + SHIFT + Z | Show minimized window |
| SUPER + G | Trigger skin action |

## Windows and layout

| Keys | Action |
|---|---|
| SUPER + V | Toggle floating on active window |
| SUPER + P | Toggle pseudo-tiling |
| SUPER + J | Toggle split direction (Dwindle layout) |
| ALT + Tab | Cycle to next window |
| SUPER + Arrow keys | Move window focus |
| SUPER + Left-drag | Move window |
| SUPER + Right-drag | Resize window |

## Workspaces and gestures

| Keys | Action |
|---|---|
| SUPER + 1–9, 0 | Switch to workspace 1–10 |
| SUPER + SHIFT + 1–9, 0 | Move window to workspace 1–10 |
| SUPER + S | Toggle scratchpad |
| SUPER + SHIFT + S | Move window to scratchpad |
| SUPER + Scroll down / up | Next / previous workspace |
| Three-finger horizontal swipe | Switch workspaces |

## Screenshots and hardware keys

| Keys | Action |
|---|---|
| Print | Full screenshot, saved to `~/Pictures/arkeko_<timestamp>.png` |
| SHIFT + Print | Region screenshot, copied to clipboard |
| Volume up / down | Change volume by 5% (max 100%) |
| Mute / Mic mute | Toggle speakers / microphone |
| Brightness up / down | Change brightness by 5% |
| Play / Pause | Play or pause media |
| Next / Previous | Skip track |

# Setup

> ArkekoOS is in early development. Try it in a virtual machine or on a spare drive first.

**Before you start**

1. Install Arch Linux by following the [Arch installation guide](https://wiki.archlinux.org/title/Installation_guide). The `archinstall` command on the Arch ISO is an easier option.
2. New to Hyprland? Read the [Hyprland getting started guide](https://wiki.hypr.land/Getting-Started/).
3. OpenTabletDriver is pre-installed for tablet support. Read [OpenTabletDriver](https://github.com/OpenTabletDriver/OpenTabletDriver) for the source code. 

You need a regular user that can use `sudo`.


**1. Install the packages**

```bash
sudo pacman -S --needed git base-devel hyprland quickshell hyprpaper hyprpolkitagent \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt5-wayland qt6-wayland \
  pipewire pipewire-pulse wireplumber networkmanager upower papirus-icon-theme \
  kitty dolphin firefox kate rofi grim slurp wl-clipboard playerctl brightnessctl \
  noto-fonts sddm
```

**2. Optional: tablet driver**

```bash
git clone https://aur.archlinux.org/opentabletdriver.git
(cd opentabletdriver && makepkg -si)

```

**3. Copy ArkekoOS into place**

This replaces your Hyprland config, so the old one is backed up first.

```bash
git clone https://github.com/AHQRK/arkekoOS.git
sudo cp -r arkekoOS/arkeko-shell /
[ -d ~/.config/hypr ] && cp -r ~/.config/hypr ~/.config/hypr.backup
mkdir -p ~/.config/hypr ~/Wallpapers
cp arkekoOS/hyprland.lua arkekoOS/hyprpaper.conf ~/.config/hypr/
```

Put at least one image in `~/Wallpapers`.

**4. Turn on networking and the login screen**

```bash
sudo systemctl enable NetworkManager sddm
sudo reboot
```

At the login screen, choose **Hyprland** and sign in.

# Testing

The ISO is built and has been tested for basic booting and installation. The ISO can not be 
practically tested beyond this because of performance issues with my virtual machine.


# Development & AI Usage

I'm a solo developer, so this project is heavily AI-assisted, and most of the documentation will be AI-written. Without AI, it would take much longer to build. I test AI-generated code and look for bugs before pushing it. If you're opposed to AI, I plan to eventually make an AI-free version of this OS. For now, though, most of the code will be heavily AI-assisted to save time, including some time for testing and debugging.

All bug reports are welcome!
