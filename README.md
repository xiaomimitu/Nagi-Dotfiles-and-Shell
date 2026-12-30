# nagi

<img src="assets/nagi-logo.png" width="160" alt="nagi logo">

Hyprland dotfiles with our own Quickshell shell. Arch and NixOS.

## Install

    ./install.sh

It detects your distro and GPU and does the rest; you only type your sudo password.
`./install.sh --menu` lets you pick GPU and theme. On NixOS (with or without flakes)
it writes `/etc/nixos/nagi.nix`, imports it from `configuration.nix` and rebuilds,
restoring your config if the rebuild fails. Needs Hyprland 0.55 or newer; on older
NixOS channels it takes Hyprland from unstable. Old files are backed up in
`~/.local/state/nagi/backup-*`.

## Rices

momiji, tsukimi, candy, akane, blocks (your wallpapers), koi, aurora, hanami (made for nagi).

## Extras

A music visualizer (cava) in the bar, on the wallpaper and lock screen; themed
particles on the lock screen; type a sum in the app grid for the answer, or
`>command` to run one.

## Terminal rice

btop, Neovim and fastfetch (with your distro's logo) recolour with the theme. Neovim needs
no plugins: `Space e` files, `Space w` save, `Space q` quit, `Space /` clear search.

## Every rice moves differently

| Rice | Tiling | Bar |
| --- | --- | --- |
| momiji | dwindle | islands |
| tsukimi | master (center) | dock |
| candy | master (left) | full |
| akane | scrolling (right) | islands |
| blocks | dwindle | full |
| koi | scrolling (down) | dock |
| aurora | master (top) | islands |
| hanami | master (right) | dock |

## Keys

| Keys | Does |
| --- | --- |
| Super + Return | kitty |
| Super + Space | app grid |
| Super + T | theme switcher |
| Super + Tab | window overview |
| Super + C | control center |
| Super + N | notifications |
| Super + V | clipboard |
| Super + M | media player |
| Super + , | settings / setup wizard |
| Super + Shift + S | screenshot and draw (C copy, S save, Ctrl+Z undo) |
| Super + Esc | lock |
| Super + Shift + E | logout screen (arrows + Enter, or L S E R P; Esc cancels) |
| Super + h j k l | focus (add Shift to move) |
| Super + 1..0 | workspaces (add Shift to send) |
| Super + Q / F / Shift+Space | close / fullscreen / float |
| Super + Shift + F | maximize |
| Alt + Tab | next window |
| Super + Ctrl + h j k l | resize |
| Super + ` | drop-down terminal |
| Super + Y | switch layout (tiling, scrolling, master) |
| Super + / | keybind list |
| Super + I | fireworks intro (Enter closes it) |

## Your own rice

Put `name.mp4` in `~/.config/nagi/wallpapers/` and this in `~/.config/nagi/themes/name.json`:

    {"name": "name", "title": "My rice", "wallpaper": "name.mp4", "barPosition": "top",
     "radius": 18, "gap": 12, "motion": "spring", "style": "glass", "mode": "dark", "font": "Inter"}

motion: snap, spring, float. style: glass, solid, outline. mode: dark, light.
Then `nagi-thumbs && nagi-theme name`, and restart the shell so the list updates.

Own Hyprland tweaks: `~/.config/hypr/user.lua`.

## If something breaks

Run `nagi-doctor` (writes `~/nagi-report.txt`). `Super + Shift + R` restarts the shell.

Run `qs -c nagi` in a terminal and read the errors. To go back, copy the files
from the backup folder over `~/.config`.

The bundled wallpaper videos you supplied belong to their original artists.
Check their terms before publishing this folder.

## Max mode

On by default: flowing borders, wallpaper effects, the distro logo halo and tickers. If a PC lags, turn it off with the **Max mode** tile in the control center. The Neon Drive and Nebula Warp wallpapers are rendered on your PC during install.
