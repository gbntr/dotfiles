# Gerenciamento de Pacotes CachyOS / Arch
alias pacin="sudo pacman -S"
alias pacup="sudo pacman -Syu"
alias pacrem="sudo pacman -Rns"
alias pacsearch="pacman -Ss"
alias pacclean="sudo pacman -Sc"
alias cachy-mirrors="sudo cachyos-rate-mirrors"

# AUR Helpers
if command -v paru &> /dev/null; then
    alias aurin="paru -S"
    alias aurup="paru -Sua"
elif command -v yay &> /dev/null; then
    alias aurin="yay -S"
    alias aurup="yay -Sua"
fi

# Atualização Segura e Automática (substitui o arch-update sem mexer em .pacnew)
safe-update() {
    echo "🚀 [1/4] Atualizando repositórios oficiais (CachyOS + Arch)..."
    sudo pacman -Syu --noconfirm

    if command -v yay &> /dev/null; then
        echo "📦 [2/4] Atualizando pacotes do AUR..."
        yay -Sua --noconfirm --answerdiff None --answerclean None
    fi

    if command -v flatpak &> /dev/null; then
        echo "🧩 [3/4] Atualizando Flatpaks..."
        flatpak update -y
    fi

    echo "🧹 [4/4] Limpando cache antigo de pacotes (mantendo últimas 3 versões)..."
    sudo paccache -rk3 -q 2>/dev/null || true
    sudo paccache -ruk0 -q 2>/dev/null || true

    echo "✅ Sistema atualizado com segurança!"
}
alias arch-update="safe-update"
alias up="safe-update"
