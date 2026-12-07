#!/usr/bin/env bash
# Bootstrap pós-instalação EXCLUSIVO para CachyOS/Arch (Hyprland Lua + Noctalia Shell).
# NÃO execute no Bazzite / Fedora Atomic — consulte BAZZITE.md para cópia seletiva.
set -e

DOTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Validar Arch/CachyOS
echo "==> [1/6] Validando sistema..."
if [ ! -f /etc/os-release ]; then echo "ERRO: /etc/os-release ausente" >&2; exit 1; fi
# shellcheck disable=SC1091
. /etc/os-release
case "${ID:-} ${ID_LIKE:-}" in
    *cachyos*|*arch*) echo "    Sistema: ${PRETTY_NAME:-$ID}" ;;
    *)
        echo "ERRO: este install.sh é exclusivo para Arch/CachyOS (ID=${ID:-desconhecido})." >&2
        echo "      Se você está no Bazzite / Fedora Atomic, NÃO rode este script: leia BAZZITE.md para copiar apenas o que precisa." >&2
        exit 1
        ;;
esac

# 2. Espelhos
echo "==> [2/6] Otimizando espelhos (cachyos-rate-mirrors)..."
if command -v cachyos-rate-mirrors >/dev/null 2>&1; then
    sudo cachyos-rate-mirrors
else
    echo "    cachyos-rate-mirrors indisponível; pulando."
fi

# 3. Pacotes
echo "==> [3/6] Instalando pacotes via pacman..."
sudo pacman -Syu --noconfirm
PKGS=(
    # Ferramentas base e terminais
    git zsh neovim ripgrep fd fzf brightnessctl lsd zoxide helix btop
    kitty alacritty nautilus qt5ct qt6ct adw-gtk-theme polkit-kde-agent
    ttf-jetbrains-mono-nerd inter-font noto-fonts-emoji

    # Hyprland (0.55+ com suporte a Lua) e portais Wayland
    hyprland xdg-desktop-portal-hyprland hyprlock hypridle hyprsunset hyprpicker hyprshutdown

    # Noctalia Shell (v5) e dependências de sessão
    noctalia pipewire wireplumber libnotify grim slurp jq cliphist playerctl
    power-profiles-daemon inotify-tools bluez-utils networkmanager wf-recorder

    # Plugins do Zsh
    zsh-autosuggestions zsh-syntax-highlighting
)
FAILED=()
if ! sudo pacman -S --needed --noconfirm "${PKGS[@]}"; then
    echo "    Instalação em lote falhou; tentando pacote a pacote..."
    for p in "${PKGS[@]}"; do
        sudo pacman -S --needed --noconfirm "$p" || FAILED+=("$p")
    done
fi
[ ${#FAILED[@]} -eq 0 ] || echo "    AVISO: alguns pacotes não foram instalados diretamente via pacman: ${FAILED[*]}"

# 4. Copiar configurações
echo "==> [4/6] Copiando configurações..."
mkdir -p ~/.config
cp -r "$DOTS_DIR"/.config/* ~/.config/
[ -f ~/.zshrc ] && [ ! -f ~/.zshrc.pre-dots ] && cp ~/.zshrc ~/.zshrc.pre-dots
cp "$DOTS_DIR/.zshrc" ~/.zshrc
chmod +x ~/.config/hypr/scripts/*.sh 2>/dev/null || true

# Oh My Zsh + plugins usados pelo .zshrc (idempotente)
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "    Instalando Oh My Zsh..."
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
mkdir -p "$ZSH_CUSTOM_DIR/plugins"
for plug in zsh-autosuggestions zsh-syntax-highlighting; do
    [ -d "$ZSH_CUSTOM_DIR/plugins/$plug" ] || git clone --depth 1 "https://github.com/zsh-users/$plug" "$ZSH_CUSTOM_DIR/plugins/$plug"
done

# 5. Zen Browser (opcional)
echo "==> [5/6] Restaurando perfil do Zen Browser (se existir)..."
if [ -f "$DOTS_DIR/tools/zen/zen_profile_backup.tar.gz" ]; then
    "$DOTS_DIR/tools/zen/restore_zen.sh" || echo "    AVISO: restauração do Zen falhou (instale o Zen e rode tools/zen/restore_zen.sh)"
fi

# 6. Shell padrão
echo "==> [6/6] Definindo Zsh como shell padrão..."
ZSH_BIN="$(command -v zsh)"
if [ "$SHELL" != "$ZSH_BIN" ]; then chsh -s "$ZSH_BIN"; else echo "    Zsh já é o shell padrão."; fi

echo "==> Concluído. Reinicie a sessão e escolha Hyprland no gerenciador de login."
