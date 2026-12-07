# PATH
export PATH="$HOME/bin:$HOME/.opencode/bin:$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.juliaup/bin:$HOME/.spicetify:$PATH"

export EDITOR="code --wait"
export VISUAL="code --wait"

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="superjarin"

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# Histórico
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

# Editor
alias helix="/usr/bin/hx"
alias shx="sudo -E /usr/bin/hx"

# ls → lsd
alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

# Utilitários
alias dotsync='~/github/dotfiles/push_to_dots.sh'
alias wifi='nm-connection-editor && disown'
alias sdn='shutdown now'
alias fixpad='echo "Reiniciando touchpad Dell I2C..." && sudo modprobe -r i2c_hid_acpi && sleep 1 && sudo modprobe i2c_hid_acpi && echo "Touchpad reiniciado!"'

# Timezone
alias tzbr="sudo timedatectl set-timezone America/Sao_Paulo && echo 'Timezone: Brasil (SP)'"
alias tzus="sudo timedatectl set-timezone America/New_York && echo 'Timezone: US (Eastern)'"
alias tzchi="sudo timedatectl set-timezone America/Chicago && echo 'Timezone: US (Central)'"


alias ffw="fastfetch --logo windows"
alias hyprpm="/usr/bin/hyprpm"

# Aliases do ecossistema CachyOS/Arch
[[ -f ~/.config/zsh/arch_aliases.zsh ]] && source ~/.config/zsh/arch_aliases.zsh

# Ferramentas (devem ficar no final)
source <(fzf --zsh)
eval "$(zoxide init zsh)"

# GPG Agent para SSH
export GPG_TTY=$(tty)
gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1

if [ -z "$SSH_AUTH_SOCK" ]; then
    export SSH_AUTH_SOCK=$(gpgconf --list-dirs agent-ssh-socket)
fi
alias cursor-x11='cursor --ozone-platform=x11 --no-sandbox'


# Added by Antigravity CLI installer
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.local/lib/npm/bin:$PATH"
export PATH="$PATH:$HOME/.dotnet/tools"

# --- C# Environment Setup ---

# Criar aplicação console com estrutura clássica (com namespace e Main)
csnew() {
    dotnet new padrao-poo -n "$1" &&
    cd "$1"
}

# Criar projeto na pasta atual com estrutura clássica
csinit() {
    dotnet new padrao-poo
}

# Executar rapidamente
alias csr='dotnet run'
alias csb='dotnet build'
alias csclean='dotnet clean'

# Docker Control (Subir e Descer rapidamente)
alias dockup='sudo systemctl start docker.service docker.socket && echo "🐳 Docker iniciado!"'
alias dockdown='docker stop $(docker ps -q) 2>/dev/null; sudo systemctl stop docker.service docker.socket && echo "🛑 Docker parado!"'
alias dockstatus='systemctl is-active docker.service'


