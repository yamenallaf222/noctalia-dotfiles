#!/usr/bin/env bash
# Link this repo's folders/files into place (~/.config, ~/.local/state). Existing folders are backed up first.
# Usage: ./install.sh   (safe to run again)
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"

# repo folder -> real location. Wrong links and real folders are backed up, then linked.
links=(
    "hypr:$HOME/.config/hypr"
    "noctalia:$HOME/.config/noctalia"
    "noctalia-state:$HOME/.local/state/noctalia"   # Super+Z settings (settings.toml)
    "fish:$HOME/.config/fish"
    "kitty:$HOME/.config/kitty"
    "uwsm/env:$HOME/.config/uwsm/env"               # UWSM session env (BROWSER, TERM, QT, cursors)
    "xdg/mimeapps.list:$HOME/.config/mimeapps.list" # default apps (Chrome for links, Dolphin, etc.)
    "bin/cachyfetch:$HOME/.local/bin/cachyfetch"   # animated logo, fish greeting
    "bin/keyring-unlock:$HOME/.local/bin/keyring-unlock"   # pop the keyring unlock window by hand
)
for pair in "${links[@]}"; do
    name="${pair%%:*}"
    target="${pair#*:}"
    mkdir -p "$(dirname "$target")"
    if [ "$(readlink -f "$target")" = "$repo/$name" ]; then
        echo "ok      $target"
        continue
    fi
    if [ -e "$target" ] || [ -L "$target" ]; then
        backup="$target.bak-$(date +%Y%m%d-%H%M%S)"
        mv "$target" "$backup"
        echo "backup  $target -> $backup"
    fi
    ln -s "$repo/$name" "$target"
    echo "linked  $target -> $repo/$name"
done

# udev rules -> /etc/udev/rules.d (checked first; sudo only when something changed)
changed=0
for rule in "$repo"/udev/*.rules; do
    dest="/etc/udev/rules.d/$(basename "$rule")"
    if cmp -s "$rule" "$dest"; then
        echo "ok      $dest"
        continue
    fi
    udevadm verify --no-style "$rule" >/dev/null || { echo "invalid $rule"; exit 1; }
    sudo install -m 644 "$rule" "$dest"
    echo "copied  $dest"
    changed=1
done
if [ "$changed" = 1 ]; then
    sudo udevadm control --reload && sudo udevadm trigger
fi
