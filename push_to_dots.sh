#!/usr/bin/env bash
# Sistema -> Repositório
set -e

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "==> Coletando configurações do sistema para o repositório..."
mkdir -p "$DOTS_DIR/.config"

for d in hypr nvim zsh; do
    if [ -d "$HOME/.config/$d" ]; then
        # Espelho exato: remove o antigo para refletir deleções
        rm -rf "${DOTS_DIR:?}/.config/$d"
        cp -r "$HOME/.config/$d" "$DOTS_DIR/.config/"
    else
        echo "    AVISO: ~/.config/$d não existe; ignorado."
    fi
done
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$DOTS_DIR/.zshrc"

# Higiene: lixo transitório e repositórios aninhados
find "$DOTS_DIR/.config/nvim" \( -name '.git' -o -name '*.swp' -o -name '*.swo' -o -name 'lazy-lock.json' \) -prune -exec rm -rf {} + 2>/dev/null || true

echo "==> Operação concluída. Resumo das alterações locais:"
cd "$DOTS_DIR" && git status --short
