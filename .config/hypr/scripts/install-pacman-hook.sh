#!/usr/bin/env bash
# Exclusivo para Arch/CachyOS (pacman) — não usar no Bazzite/Fedora Atomic.
set -euo pipefail

HOOK_DIR="/etc/pacman.d/hooks"
HOOK_FILE="$HOOK_DIR/99-hyprland-plugins-rebuild.hook"

sudo mkdir -p "$HOOK_DIR"
sudo tee "$HOOK_FILE" >/dev/null <<EOF
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = hyprland
Target = hyprgraphics
Target = aquamarine
Target = hyprutils
Target = hyprcursor
Target = hyprlang
Target = hyprland-protocols

[Action]
Description = Recompilando plugins do Hyprland (HyprGlass e Hyprspace)...
When = PostTransaction
Exec = $HOME/.config/hypr/scripts/rebuild-hypr-plugins.sh
EOF

sudo chmod 644 "$HOOK_FILE"
echo "Hook instalado com sucesso em $HOOK_FILE"
