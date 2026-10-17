# Dotfiles: CachyOS + Hyprland (Lua) + MacShell

Configuração pessoal para **CachyOS** com **Hyprland** (arquitetura nativa em Lua, Hyprland 0.55+) e o shell visual **MacShell** (Liquid Glass estilo macOS Tahoe). A sincronização é feita exclusivamente por scripts de cópia explícita (`cp -r`), sem GNU Stow, Chezmoi, Yadm ou daemons em background.

---

## 1. Visão Geral

| Componente | Descrição |
|---|---|
| **CachyOS** (x86-64) | Base Arch com kernels otimizados (`linux-cachyos`), repositórios x86-64-v3/v4 e `cachyos-rate-mirrors` |
| **Hyprland (Lua)** | Configuração 100% modular em Lua (`hyprland.lua`), padrão do Hyprland 0.55+. Elimina a sintaxe legada e integra-se diretamente com o runtime do MacShell (`hl.config`, `hl.dsp`, `hl.bind`, `hl.layer_rule`) |
| **MacShell** | Menu bar + Dock estilo macOS Tahoe com Liquid Glass ([0-ss/MacShell](https://github.com/0-ss/MacShell)). Integra barra, dock, central de controle, notificações, Spotlight, seletor de emojis, histórico de clipboard e tela de bloqueio (**MacLock**) |
| **Neovim** | Configuração moderna em Lua (`lazy.nvim`) em `.config/nvim/` |
| **Zsh** | Oh My Zsh, `.zshrc` saneado sem referências ao Fedora e com aliases CachyOS/Arch em `.config/zsh/arch_aliases.zsh` |
| **Zen Browser** | Rotinas completas de backup e restauração de perfil em `tools/zen/` |

### Estrutura da Árvore

```text
dotfiles/
├── .config/
│   ├── hypr/
│   │   ├── hyprland.lua             # Entrada principal (require de módulos)
│   │   ├── input.lua                # Teclado (us/br), touchpad e gestos de 3/4 dedos
│   │   ├── look.lua                 # Layouts (scrolling/dwindle), blur, bordas e animações
│   │   ├── rules.lua                # Regras de janela e layer rules com blur pro MacShell
│   │   ├── binds.lua                # Atalhos do sistema e integrações com o MacShell/MacLock
│   │   ├── autostart.lua            # Inicialização de sessão, polkit, clipboard e MacShell
│   │   └── scripts/
│   │       └── start_macshell.sh    # Supervisor de execução idempotente do MacShell
│   ├── nvim/                        # Árvore limpa do Neovim
│   └── zsh/
│       └── arch_aliases.zsh         # Aliases pacman/paru/yay/cachyos
├── tools/
│   └── zen/
│       ├── backup_zen.sh            # Backup seguro do perfil Zen
│       ├── restore_zen.sh           # Restauração automática no CachyOS
│       └── zen_profile_backup.tar.gz# Tarball do perfil
├── .zshrc                           # Shell configuration principal
├── install.sh                       # Bootstrap e pós-instalação no CachyOS
├── push_to_dots.sh                  # Sistema -> Repositório
├── apply_to_system.sh               # Repositório -> Sistema
├── AUDIT_GIT.md                     # Relatório de auditoria passiva em ~/github
└── README.md
```

### Arquitetura Hyprland Lua + MacShell

O **MacShell** utiliza internamente o dispatcher em Lua do Hyprland (`hyprctl dispatch 'hl.dsp.*'` e `hyprctl eval 'hl.config(...)'`). Por isso, a configuração em `hyprland.lua` é o formato ideal e 100% compatível:

- **Layer Rules com Blur:** Configuradas em `rules.lua` para os namespaces `macdock`, `macspot`, `macbarbg` e `macshot`.
- **Notificações:** O MacShell assume a propriedade do serviço D-Bus `org.freedesktop.Notifications`. O script `start_macshell.sh` garante que daemons concorrentes (`dunst`, `mako`, `swaync`, `waybar`) não conflitem.
- **Atalhos MacShell:**
  - `SUPER + Espaço` ou `SUPER + D`: Abre o Spotlight / launcher.
  - `SUPER + V`: Histórico de clipboard visual.
  - `SUPER + .`: Seletor de emojis.
  - `ALT + Tab` / `ALT + SHIFT + Tab`: Switcher de janelas estilo macOS com visualização em tempo real.
  - `CTRL + ALT + W`: Seletor de papéis de parede.
  - `SUPER + S`: Captura de área (Screenshot).
  - `SUPER + ALT + L`: Bloqueio de sessão via **MacLock** com Liquid Glass (`lock-via-ipc.sh`).
  - `SUPER + ALT + K`: Bloqueia e suspende o sistema.
  - `SUPER + SHIFT + Espaço`: Alterna o layout de teclado (`us` <-> `br`).

---

## 2. Guia Passo a Passo de Instalação e Formatação (Ventoy)

### 2.1 Preparar o Pendrive com Ventoy

1. Baixe o instalador do Ventoy em <https://www.ventoy.net>.
2. Instale no pendrive (**atenção: formata a unidade**):
   ```bash
   # Exemplo no Linux (confira a unidade correta com lsblk antes de rodar):
   sudo sh Ventoy2Disk.sh -i /dev/sdX
   ```
3. Baixe a ISO mais recente do **CachyOS Desktop Edition** em <https://cachyos.org/download/>.
4. Copie a imagem `.iso` diretamente para a partição de dados criada pelo Ventoy.

### 2.2 Boot UEFI

1. Reinicie e entre na BIOS/UEFI (`F2`, `F12`, `Del` ou `Esc`).
2. Desative o **Secure Boot**.
3. Selecione o pendrive no menu de boot UEFI e inicie a ISO do CachyOS em modo normal.

### 2.3 Opções no Instalador Gráfico (Calamares)

| Configuração | Opção Recomendada | Justificativa |
|---|---|---|
| **Ambiente de Desktop** | **Hyprland** | Instala automaticamente drivers gráficos (Intel/AMD/NVIDIA), renderizadores Wayland e portais XDG configurados |
| **Particionamento** | **Erase disk (Apagar disco) com Btrfs** | Cria estrutura padrão de subvolumes (`@` para raiz e `@home` para dados do usuário) |
| **Snapshots** | **Snapper Ativado** | Snapshots automáticos a cada atualização de pacotes integrados ao bootloader |
| **Bootloader** | **systemd-boot** (ou GRUB) | Rápido, moderno e confiável no CachyOS |
| **Kernel** | **`linux-cachyos`** | Kernel padrão com patches de baixa latência e escalonador otimizado |

Complete os dados de usuário, confirme e deixe a instalação terminar. Ao final, remova o pendrive e reinicie.

---

## 3. Procedimento do Primeiro Boot

1. **Conectar à rede e verificar conectividade:**
   ```bash
   nmcli device wifi list
   nmcli device wifi connect "NOME_DO_WIFI" password "SUA_SENHA"
   ping -c 3 archlinux.org
   ```
2. **Clonar os dotfiles:**
   ```bash
   sudo pacman -S --needed git
   mkdir -p ~/github && cd ~/github
   git clone https://github.com/gbntr/dotfiles.git
   cd dotfiles
   ```
3. **Executar o bootstrap automatizado:**
   ```bash
   ./install.sh
   ```
   O instalador executa sequencialmente:
   - Validação da base CachyOS/Arch.
   - Otimização da lista de mirrors com `cachyos-rate-mirrors`.
   - Instalação de pacotes essenciais (Hyprland, Quickshell, Qt6, fontes, utilitários).
   - Clone e bootstrap do repositório do **MacShell** e **MacLock**.
   - Cópia espelho das configurações para `~/.config/` e `.zshrc`.
   - Instalação do Oh My Zsh e plugins essenciais.
   - Restauração automática do perfil do navegador Zen.
   - Configuração do Zsh como shell padrão.
4. Faça logout e entre novamente na sessão **Hyprland**.

---

## 4. Guia de Operação e Sincronização

A sincronização é simples, direta e transparente, sem intermediários:

| Comando | Origem -> Destino | Ação |
|---|---|---|
| `./push_to_dots.sh` | **Sistema -> Repositório** | Coleta `~/.config/{hypr,nvim,zsh}` e `~/.zshrc` para o repo e exibe o resumo com `git status --short` |
| `./apply_to_system.sh` | **Repositório -> Sistema** | Aplica todas as configurações do repo no sistema local (`~/.config` e `~/.zshrc`) |

Após rodar `./apply_to_system.sh`, recarregue a sessão Hyprland instantaneamente:
```bash
hyprctl reload
```

### Ciclo Diário de Alterações

```bash
cd ~/github/dotfiles
./push_to_dots.sh       # traz o estado atual do sistema para o repositório
git diff                # revise todas as alterações
git add -A
git commit -m "chore(hypr): ajuste nas bordas e atalhos"
git push
```

### Backup e Restauração do Zen Browser

- **Fazer novo backup:**
  ```bash
  tools/zen/backup_zen.sh
  ```
  Gera o arquivo `tools/zen/zen_profile_backup.tar.gz` contendo abas, histórico, favoritos, extensões e customizações de interface. Exclui caches pesados e arquivos de credenciais (`cookies.sqlite`, `logins.db`, `key4.db`).
- **Restaurar manualmente:**
  ```bash
  tools/zen/restore_zen.sh
  ```
  Detecta se o Zen está instalado nativamente ou via Flatpak e restaura preservando cópia do perfil anterior.

---

## 5. Checklist Pós-Instalação

- [ ] **Chaves SSH:** Gere novas chaves para o sistema novo:
  ```bash
  ssh-keygen -t ed25519 -C "seu_email@dominio.com"
  cat ~/.ssh/id_ed25519.pub
  ```
  Adicione a chave pública na sua conta do GitHub.
- [ ] **Chaves GPG:** Configure ou importe suas chaves GPG, caso use assinatura de commits (`gpg --list-secret-keys`).
- [ ] **Monitores:** Execute `hyprctl monitors` para listar seus monitores e taxas de atualização. Se desejar fixar resoluções ou posições, configure em `~/.config/hypr/hyprland.lua`.
- [ ] **Auditoria de Repositórios:** Consulte [`AUDIT_GIT.md`](AUDIT_GIT.md) para verificar projetos em `~/github` que necessitam de commit ou sincronização (atenção ao `monitor-layout` que estava sem upstream remoto configurado).
- [ ] **Personalização do MacShell:** Pressione `SUPER + D`, acesse as configurações do MacShell ou rode:
  ```bash
  qs -c MacShell ipc call settings open
  ```
  Ajuste o comportamento do Dock, posição dos widgets e estilo de transparência conforme sua preferência.
