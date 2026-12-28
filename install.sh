#!/usr/bin/env bash
set -euo pipefail
app="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/app"
link="$HOME/.config/quickshell/focus"

command -v qs >/dev/null || { echo "Install Quickshell first: sudo pacman -S quickshell" >&2; exit 1; }
if [[ -e $link && ! -L $link ]]; then
    echo "$link is a real folder, not a link. Move it away first." >&2
    exit 1
fi
for tool in pw-play notify-send; do
    command -v "$tool" >/dev/null || { echo "$tool is missing. Install pipewire-audio and libnotify first." >&2; exit 1; }
done
mkdir -p "${link%/*}"
ln -sfn "$app" "$link"
echo "Linked $link"
