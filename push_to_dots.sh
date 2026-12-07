#!/usr/bin/env bash
# Sistema -> Repositório (uso pessoal do autor no CachyOS)
# ATENÇÃO: após rodar este script, revise `git diff` para garantir que
# caminhos locais (ex.: /home/<user>) ou plugins locais não sejam enviados sem saneamento.
set -e

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "==> Coletando configurações do sistema para o repositório..."
mkdir -p "$DOTS_DIR/.config"

# 1. Hyprland (apenas arquivos Lua ativos, xdph.conf e scripts — nunca plugins/*.so, *.bak ou macshell.lua)
if [ -d "$HOME/.config/hypr" ]; then
    rm -rf "${DOTS_DIR:?}/.config/hypr"
    mkdir -p "$DOTS_DIR/.config/hypr/scripts"
    for f in "$HOME/.config/hypr/"*.lua; do
        [ -f "$f" ] || continue
        [ "$(basename "$f")" = "macshell.lua" ] && continue
        cp "$f" "$DOTS_DIR/.config/hypr/"
    done
    [ -f "$HOME/.config/hypr/xdph.conf" ] && cp "$HOME/.config/hypr/xdph.conf" "$DOTS_DIR/.config/hypr/"
    if [ -d "$HOME/.config/hypr/scripts" ]; then
        cp -r "$HOME/.config/hypr/scripts/"* "$DOTS_DIR/.config/hypr/scripts/" 2>/dev/null || true
        rm -f "$DOTS_DIR/.config/hypr/scripts/start_macshell.sh"
    fi
fi

# 2. Noctalia Shell (apenas config.toml — nunca *.bak nem plugins-local/)
if [ -f "$HOME/.config/noctalia/config.toml" ]; then
    rm -rf "${DOTS_DIR:?}/.config/noctalia"
    mkdir -p "$DOTS_DIR/.config/noctalia"
    cp "$HOME/.config/noctalia/config.toml" "$DOTS_DIR/.config/noctalia/config.toml"
fi

# 3. Terminais e monitor de sistema (configs + temas gerados pelo Noctalia)
if [ -d "$HOME/.config/kitty" ]; then
    rm -rf "${DOTS_DIR:?}/.config/kitty"
    mkdir -p "$DOTS_DIR/.config/kitty/themes"
    [ -f "$HOME/.config/kitty/kitty.conf" ] && cp "$HOME/.config/kitty/kitty.conf" "$DOTS_DIR/.config/kitty/"
    [ -f "$HOME/.config/kitty/themes/noctalia.conf" ] && cp "$HOME/.config/kitty/themes/noctalia.conf" "$DOTS_DIR/.config/kitty/themes/"
fi

if [ -d "$HOME/.config/alacritty" ]; then
    rm -rf "${DOTS_DIR:?}/.config/alacritty"
    mkdir -p "$DOTS_DIR/.config/alacritty/themes"
    [ -f "$HOME/.config/alacritty/alacritty.toml" ] && cp "$HOME/.config/alacritty/alacritty.toml" "$DOTS_DIR/.config/alacritty/"
    [ -f "$HOME/.config/alacritty/themes/noctalia.toml" ] && cp "$HOME/.config/alacritty/themes/noctalia.toml" "$DOTS_DIR/.config/alacritty/themes/"
fi

if [ -d "$HOME/.config/btop" ]; then
    rm -rf "${DOTS_DIR:?}/.config/btop"
    mkdir -p "$DOTS_DIR/.config/btop/themes"
    [ -f "$HOME/.config/btop/btop.conf" ] && cp "$HOME/.config/btop/btop.conf" "$DOTS_DIR/.config/btop/"
    [ -f "$HOME/.config/btop/themes/noctalia.theme" ] && cp "$HOME/.config/btop/themes/noctalia.theme" "$DOTS_DIR/.config/btop/themes/"
fi

# 4. GTK 3 / GTK 4 (sem bookmarks pessoais nem thumbnails)
for gtk_dir in gtk-3.0 gtk-4.0; do
    if [ -d "$HOME/.config/$gtk_dir" ]; then
        rm -rf "${DOTS_DIR:?}/.config/$gtk_dir"
        mkdir -p "$DOTS_DIR/.config/$gtk_dir"
        for f in settings.ini gtk.css noctalia.css noctalia-extensions.css; do
            [ -f "$HOME/.config/$gtk_dir/$f" ] && cp "$HOME/.config/$gtk_dir/$f" "$DOTS_DIR/.config/$gtk_dir/"
        done
    fi
done

# 5. Qt5ct / Qt6ct
if [ -d "$HOME/.config/qt5ct/colors" ]; then
    rm -rf "${DOTS_DIR:?}/.config/qt5ct"
    mkdir -p "$DOTS_DIR/.config/qt5ct/colors"
    [ -f "$HOME/.config/qt5ct/colors/noctalia.conf" ] && cp "$HOME/.config/qt5ct/colors/noctalia.conf" "$DOTS_DIR/.config/qt5ct/colors/"
fi

if [ -d "$HOME/.config/qt6ct" ]; then
    rm -rf "${DOTS_DIR:?}/.config/qt6ct"
    mkdir -p "$DOTS_DIR/.config/qt6ct/colors"
    [ -f "$HOME/.config/qt6ct/qt6ct.conf" ] && cp "$HOME/.config/qt6ct/qt6ct.conf" "$DOTS_DIR/.config/qt6ct/"
    [ -f "$HOME/.config/qt6ct/colors/noctalia.conf" ] && cp "$HOME/.config/qt6ct/colors/noctalia.conf" "$DOTS_DIR/.config/qt6ct/colors/"
fi

# 6. Neovim e Zsh
for d in nvim zsh; do
    if [ -d "$HOME/.config/$d" ]; then
        rm -rf "${DOTS_DIR:?}/.config/$d"
        cp -r "$HOME/.config/$d" "$DOTS_DIR/.config/"
    fi
done

# 7. Flags Wayland (Electron / VS Code) e .zshrc
for f in electron-flags.conf code-flags.conf; do
    [ -f "$HOME/.config/$f" ] && cp "$HOME/.config/$f" "$DOTS_DIR/.config/$f"
done
[ -f "$HOME/.zshrc" ] && cp "$HOME/.zshrc" "$DOTS_DIR/.zshrc"

# Higiene: lixo transitório e repositórios aninhados
find "$DOTS_DIR/.config/nvim" \( -name '.git' -o -name '*.swp' -o -name '*.swo' -o -name 'lazy-lock.json' \) -prune -exec rm -rf {} + 2>/dev/null || true

echo "==> Operação concluída. Resumo das alterações locais:"
cd "$DOTS_DIR" && git status --short
