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
