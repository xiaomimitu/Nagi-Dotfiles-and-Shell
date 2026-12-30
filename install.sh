#!/usr/bin/env bash
# nagi installer: a small TUI in plain bash. Arch and NixOS.
#   ./install.sh            do everything, no questions
#   ./install.sh --menu     choose GPU and theme yourself
#   ./install.sh --detect   only show what was detected
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
SHARE="$HOME/.local/share/nagi"
BIN="$HOME/.local/bin"
NIXDIR="${NAGI_NIXDIR:-/etc/nixos}"
BACKUP="$HOME/.local/state/nagi/backup-$(date +%Y%m%d-%H%M%S)"

die() { printf '\e[31m%s\e[0m\n' "$*" >&2; exit 1; }
say() { printf '\e[36m::\e[0m %s\n' "$*"; }

detect_distro() {
    local id=""
    [ -r /etc/os-release ] && id=$(. /etc/os-release; echo "${ID:-} ${ID_LIKE:-}")
    case " $id " in
        *" nixos "*) echo nixos ;;
        *" arch "*)  echo arch ;;
        *)           echo unknown ;;
    esac
}

# reads PCI vendor ids from sysfs, so no lspci needed
detect_gpus() {
    local f out=""
    for f in /sys/class/drm/card*/device/vendor; do
        [ -r "$f" ] || continue
        case "$(cat "$f")" in
            0x8086) out+=" intel" ;;
            0x1002) out+=" amd" ;;
            0x10de) out+=" nvidia" ;;
            *)      out+=" other" ;;
        esac
    done
    echo "$out" | tr ' ' '\n' | sed '/^$/d' | sort -u | tr '\n' ' ' | sed 's/ $//'
}

banner() {
    printf '\e[2J\e[H\e[35m'
    cat <<'ART'

     _ __   __ _  __ _(_)
    | '_ \ / _` |/ _` | |     ><(((º>
    | | | | (_| | (_| | |
    |_| |_|\__,_|\__, |_|     live wallpapers, one shell
                 |___/
ART
    printf '\e[0m\n'
}

# menu "title" item... -> index of the choice in $REPLY
menu() {
    local title=$1; shift
    local items=("$@") cur=0 key i
    while true; do
        banner; printf '  \e[1m%s\e[0m\n\n' "$title"
        for i in "${!items[@]}"; do
            if [ "$i" -eq "$cur" ]; then printf '  \e[7m > %s \e[0m\n' "${items[$i]}"
            else printf '     %s\n' "${items[$i]}"; fi
        done
        printf '\n  arrows or j/k, enter to pick, q to quit\n'
        IFS= read -rsn1 key || die "no input"
        if [ "$key" = $'\e' ]; then read -rsn2 -t 0.1 key || true; fi
        case "$key" in
            '[A'|k) cur=$(( (cur + ${#items[@]} - 1) % ${#items[@]} )) ;;
            '[B'|j) cur=$(( (cur + 1) % ${#items[@]} )) ;;
            q) die "cancelled" ;;
            '') REPLY=$cur; return ;;
        esac
    done
}

arch_packages() {
    local p=(hyprland quickshell qt6-multimedia qt6-multimedia-ffmpeg qt6-svg
        xdg-desktop-portal-hyprland kitty fish fastfetch eza
        btop neovim cava cliphist wl-clipboard grim brightnessctl playerctl libnotify
        ffmpeg python python-pillow
        pipewire pipewire-pulse wireplumber networkmanager bluez bluez-utils upower polkit
        ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji papirus-icon-theme mesa)
    local g
    for g in $1; do
        case $g in
            intel)  p+=(vulkan-intel intel-media-driver) ;;
            amd)    p+=(vulkan-radeon) ;;
            nvidia) p+=(nvidia-open-dkms nvidia-utils libva-nvidia-driver linux-headers) ;;
        esac
    done
    echo "${p[@]}"
}

backup() {
    [ -e "$1" ] || [ -L "$1" ] || return 0
    local rel=${1#"$HOME"/}
    mkdir -p "$BACKUP/$(dirname "$rel")"
    mv "$1" "$BACKUP/$rel"
    say "backed up $rel"
}

put() { backup "$2"; mkdir -p "$(dirname "$2")"; cp -r "$1" "$2"; }

copy_files() {
    mkdir -p "$SHARE" "$BIN"
    cp -r "$SRC/themes" "$SRC/wallpapers" "$SRC/assets" "$SHARE/"
    python3 "$SRC/tools/make_extra.py" "$SHARE/wallpapers" ||
        echo "the two extra wallpapers could not be rendered; the other themes still work"
    install -m755 "$SRC"/bin/* "$BIN/"
    put "$SRC/quickshell/nagi" "$CONFIG/quickshell/nagi"
    put "$SRC/hypr/hyprland.lua" "$CONFIG/hypr/hyprland.lua"
    put "$SRC/hypr/nagi" "$CONFIG/hypr/nagi"
    put "$SRC/kitty/kitty.conf" "$CONFIG/kitty/kitty.conf"
    put "$SRC/fish/config.fish" "$CONFIG/fish/config.fish"
    local f
    for f in "$SRC"/fish/functions/*.fish; do put "$f" "$CONFIG/fish/functions/$(basename "$f")"; done
    put "$SRC/fastfetch/config.jsonc" "$CONFIG/fastfetch/config.jsonc"
    put "$SRC/btop/btop.conf" "$CONFIG/btop/btop.conf"
    put "$SRC/nvim" "$CONFIG/nvim"
}

# adds ./nagi.nix to the imports of a configuration.nix, printing the result
add_import() {
    local out
    out=$(awk '
        done { print; next }
        /^[[:space:]]*#/ { print; next }
        /(^|[[:space:]{;])imports([[:space:]]*=|[[:space:]]*$)/ { wait = 1 }
        wait && index($0, "[") { sub(/\[/, "[ ./nagi.nix"); done = 1; print; next }
        { print }
        END { if (!done) exit 3 }
    ' "$1") && { printf '%s\n' "$out"; return 0; }
    # no imports list yet: add one right inside the module body
    awk '
        { print }
        !done && /^[[:space:]]*\{[[:space:]]*$/ { print "  imports = [ ./nagi.nix ];"; done = 1 }
        END { if (!done) exit 3 }
    ' "$1"
}

write_nagi_nix() {
    local gpus=$1 version=$2 g list=""
    for g in $gpus; do list+="\"$g\" "; done
    echo '# written by the nagi installer; delete this and its import to remove nagi'
    echo '{ pkgs, lib, ... }:'
    if [ "$(printf '0.55\n%s\n' "$version" | sort -V | head -n1)" != 0.55 ]; then
        # this channel's Hyprland cannot read a Lua config, so take it from unstable
        cat <<'NIX'
let
  unstable = import (builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz")
    { inherit (pkgs.stdenv.hostPlatform) system; config = pkgs.config; };
in
{
  imports = [ ./nagi-module.nix ];
  programs.hyprland.package = unstable.hyprland;
  programs.hyprland.portalPackage = unstable.xdg-desktop-portal-hyprland;
  hardware.graphics.package = unstable.mesa;
NIX
    else
        echo '{'
        echo '  imports = [ ./nagi-module.nix ];'
    fi
    echo "  programs.nagi = { enable = true; gpu = [ $list]; };"
    case " $gpus " in *" nvidia "*) echo '  nixpkgs.config.allowUnfree = true;' ;; esac
    echo '}'
}

setup_nixos() {
    local gpus=$1 conf="$NIXDIR/configuration.nix" version tmp f
    [ -f "$conf" ] || die "no $conf found, so I cannot add nagi to your system"
    say "I need sudo to edit $NIXDIR and rebuild"
    sudo -v
    version=$(sudo nix-instantiate --eval '<nixpkgs>' -A hyprland.version 2>/dev/null | tr -d '"') || version=""
    say "Hyprland in your channel: ${version:-unknown}"

    mkdir -p "$BACKUP/nixos"
    for f in configuration.nix nagi.nix nagi-module.nix; do
        if [ -f "$NIXDIR/$f" ]; then cp "$NIXDIR/$f" "$BACKUP/nixos/$f"; fi
    done
    tmp=$(mktemp)
    write_nagi_nix "$gpus" "${version:-0}" > "$tmp"
    sudo install -m644 "$tmp" "$NIXDIR/nagi.nix"
    sudo install -m644 "$SRC/nix/module.nix" "$NIXDIR/nagi-module.nix"
    if ! grep -qE '^[^#]*\./nagi\.nix' "$conf"; then
        add_import "$conf" > "$tmp" || { restore_nixos; die "could not edit $conf: add ./nagi.nix to its imports yourself"; }
        sudo cp "$tmp" "$conf"
    fi
    rm -f "$tmp"

    local args=(switch)
    if [ -f "$NIXDIR/flake.nix" ]; then
        args+=(--flake "$NIXDIR" --impure)
        # flakes only see files git knows about
        if [ -d "$NIXDIR/.git" ]; then sudo git -C "$NIXDIR" add -N nagi.nix nagi-module.nix; fi
    fi
    say "rebuilding NixOS, this can take a while"
    if ! sudo nixos-rebuild "${args[@]}"; then
        restore_nixos
        die "the rebuild failed, so I put your NixOS config back. Send me the error above."
    fi
}

restore_nixos() {
    local f
    for f in configuration.nix nagi.nix nagi-module.nix; do
        if [ -f "$BACKUP/nixos/$f" ]; then sudo cp "$BACKUP/nixos/$f" "$NIXDIR/$f"
        else sudo rm -f "$NIXDIR/$f"; fi
    done
}

main() {
    local distro gpus theme=momiji
    distro=$(detect_distro)
    gpus=$(detect_gpus)
    if [ "${1:-}" = --detect ]; then echo "distro: $distro"; echo "gpu: ${gpus:-none found}"; return; fi
    [ "$(id -u)" -ne 0 ] || die "run this as your normal user, not root"
    [ "$distro" != unknown ] || die "nagi supports Arch and NixOS only"

    if [ "${1:-}" = --menu ]; then
        menu "Detected: $distro, GPU: ${gpus:-none}" "Looks right" "Pick the GPU myself"
        if [ "$REPLY" -eq 1 ]; then
            local opts=(intel amd nvidia "intel nvidia" "amd nvidia" "intel amd" none)
            menu "Which GPU?" "${opts[@]}"
            gpus=${opts[$REPLY]}; [ "$gpus" = none ] && gpus=""
        fi
        local names=() t
        for t in "$SRC"/themes/*.json; do names+=("$(basename "$t" .json)"); done
        menu "Starting theme (change any time with Super+T)" "${names[@]}"
        theme=${names[$REPLY]}
    fi
    banner
    say "$distro, GPU: ${gpus:-none}"

    if [ "$distro" = arch ]; then
        say "installing packages (this also updates the system)"
        # shellcheck disable=SC2046
        sudo pacman -Syu --needed --noconfirm $(arch_packages "$gpus")
        sudo systemctl enable --now NetworkManager bluetooth || say "enable NetworkManager/bluetooth yourself"
        case " $gpus " in *" nvidia "*) say "NVIDIA cards older than Turing need a legacy driver instead" ;; esac
    else
        setup_nixos "$gpus"
    fi

    copy_files
    if command -v ffmpeg >/dev/null && python3 -c 'import PIL' 2>/dev/null; then
        NAGI_ROOT="$SHARE" "$BIN/nagi-theme" "$theme"
        NAGI_ROOT="$SHARE" "$BIN/nagi-thumbs"
    else
        mkdir -p "$HOME/.local/state/nagi"
        printf '{"name":"%s"}\n' "$theme" > "$HOME/.local/state/nagi/theme.json"
        say "theme gets built on first login"
    fi
    say "all done. Reboot, then pick Hyprland (or run start-hyprland)"
}
main "$@"
