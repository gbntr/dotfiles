#!/usr/bin/env bash
# Inicia o MacShell (Quickshell) e o relança se cair. Idempotente.
set -e

if [ ! -d "$HOME/.config/quickshell/MacShell" ]; then
    echo "MacShell não instalado (rode ./install.sh)" >&2
    exit 0
fi

# O MacShell é dono de org.freedesktop.Notifications e da barra
for svc in dunst mako swaync; do
    systemctl --user disable --now "$svc" 2>/dev/null || true
done
pkill -x waybar 2>/dev/null || true

# Não duplicar o supervisor
if pgrep -f "qs -c MacShell" >/dev/null 2>&1; then
    exit 0
fi

while :; do
    qs -c MacShell || true
    sleep 1
done
