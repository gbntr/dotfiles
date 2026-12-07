#!/usr/bin/env bash
# Repositório -> Sistema (script pessoal do autor para CachyOS)
# ATENÇÃO: se você está no Bazzite ou em outra distro, NÃO execute este script!
# Ele sobrescreve ~/.config/* e ~/.zshrc. Siga a cópia seletiva em BAZZITE.md.
set -e

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "==> Aplicando configurações do repositório no sistema..."
mkdir -p ~/.config

cp -r "$DOTS_DIR/.config/"* ~/.config/
cp "$DOTS_DIR/.zshrc" ~/.zshrc
chmod +x ~/.config/hypr/scripts/*.sh 2>/dev/null || true

echo "==> Configurações atualizadas com sucesso no sistema local."
echo "    Recarregue o Hyprland: hyprctl reload"
