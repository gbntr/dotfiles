# Dotfiles: Hyprland (Lua 0.55+) + Noctalia Shell (v5)

Configurações pessoais de **CachyOS** com **Hyprland** (arquitetura modular em Lua) e **Noctalia Shell** (v5), organizadas de forma limpa para poderem ser usadas também como **base seletiva** em outras distribuições.

> **Está no Bazzite (ou outra distro que não seja Arch/CachyOS)?**
> **NÃO copie tudo** e **NÃO rode** `./install.sh` nem `./apply_to_system.sh`.
> Siga o passo a passo de cópia seletiva e adaptação em **[`BAZZITE.md`](BAZZITE.md)**.

---

## 1. Visão Geral

| Componente | Descrição |
|---|---|
| **Hyprland (Lua)** | Configuração modular em Lua (`hyprland.lua`, Hyprland 0.55+). Inclui workspaces por monitor, layout híbrido `scrolling` + `dwindle`, regras de janela e blur/Liquid Glass. |
| **Noctalia Shell (v5)** | Shell Wayland nativo ([noctalia-dev/noctalia](https://github.com/noctalia-dev/noctalia)) com barra, launcher, central de controle, notificações, clipboard, emoji, lockscreen e geração automática de temas para apps. |
| **Terminais e CLI** | `kitty` (principal, com transparência + tema Noctalia), `alacritty` e `btop` já integrados aos temas do Noctalia. |
| **GTK / Qt / Wayland** | Configurações de `gtk-3.0`, `gtk-4.0` (com transparência sutil no Nautilus), `qt5ct`, `qt6ct`, `electron-flags.conf` e `code-flags.conf`. |
| **Neovim** | Configuração em Lua (`lazy.nvim`) em `.config/nvim/`. |
| **Zsh (CachyOS/Arch)** | `.zshrc` e `.config/zsh/arch_aliases.zsh` (uso pessoal do autor no CachyOS). |

---

## 2. O que usar como base vs. O que é específico do CachyOS

| Caminho | Uso recomendado para terceiros |
|---|---|
| `.config/hypr/` | **Base principal** — copiar e adaptar monitores (`hyprland.lua`), teclado/mouse (`input.lua`) e apps padrão (`binds.lua`). Não inclui binários `.so` de plugins. |
| `.config/noctalia/config.toml` | **Base principal** — config limpa do Noctalia (sem plugins locais pessoais). |
| `.config/kitty/`, `.config/alacritty/`, `.config/btop/` | **Copiar se usar os apps** — já integrados ao tema gerado pelo Noctalia. |
| `.config/gtk-3.0/`, `.config/gtk-4.0/`, `.config/qt5ct/`, `.config/qt6ct/` | **Opcional / recomendado** — visual consistente entre GTK, Qt e Noctalia. |
| `.config/electron-flags.conf`, `.config/code-flags.conf` | **Opcional** — ativa Wayland nativo no Electron / VS Code. |
| `.config/nvim/` | **Opcional** — setup completo do Neovim (sem `lazy-lock.json`). |
| `.zshrc`, `.config/zsh/arch_aliases.zsh` | **Específico do autor / CachyOS** — usa `pacman`, `yay`/`paru`, `cachyos-rate-mirrors` e aliases pessoais. |
| `install.sh`, `apply_to_system.sh`, `push_to_dots.sh` | **Específico do autor / CachyOS** — scripts de automação da máquina principal. |
| `.config/hypr/scripts/install-pacman-hook.sh` | **Exclusivo de Arch/CachyOS** — instala hook no `pacman` para recompilar plugins do Hyprland. |
| `tools/zen/`, `AUDIT_GIT.md` | **Pessoal do autor** — backup do Zen Browser e auditoria local de repositórios. |

---

## 3. Estrutura do Repositório

```text
dotfiles/
├── .config/
│   ├── hypr/
│   │   ├── hyprland.lua              # Entrada principal: monitores, env, workspaces, carregamento de módulos/plugins
│   │   ├── input.lua                 # Teclado (us/br), touchpad, dispositivos e gestos de 3/4 dedos
│   │   ├── look.lua                  # Layouts (dwindle/scrolling), gaps, bordas, blur, sombras e animações
│   │   ├── rules.lua                 # Regras de janela, opacidade sólida/glass e layer rules do Noctalia
│   │   ├── binds.lua                 # Atalhos do sistema, resize scrolling e integração com `noctalia msg`
│   │   ├── autostart.lua             # Polkit, histórico de clipboard (cliphist) e Noctalia Shell
│   │   ├── hyprglass.lua             # Config opcional do plugin HyprGlass (Liquid Glass)
│   │   ├── hyprspace.lua             # Config opcional do plugin Hyprspace (Overview)
│   │   ├── noctalia.lua              # Paleta gerada pelo Noctalia para bordas do Hyprland
│   │   ├── xdph.conf                 # xdg-desktop-portal-hyprland (screencopy)
│   │   └── scripts/
│   │       ├── rebuild-hypr-plugins.sh # Script opcional para compilar HyprGlass/Hyprspace
│   │       └── install-pacman-hook.sh  # Hook de pacman (exclusivo Arch/CachyOS)
│   ├── noctalia/
│   │   └── config.toml               # Configuração principal do Noctalia Shell v5
│   ├── kitty/                        # kitty.conf + themes/noctalia.conf
│   ├── alacritty/                    # alacritty.toml + themes/noctalia.toml
│   ├── btop/                         # btop.conf + themes/noctalia.theme
│   ├── gtk-3.0/ & gtk-4.0/           # settings.ini + CSS do Noctalia (sem bookmarks pessoais)
│   ├── qt5ct/ & qt6ct/               # Esquema de cores Noctalia para Qt
│   ├── nvim/                         # Configuração Neovim (lazy.nvim)
│   ├── zsh/arch_aliases.zsh          # Aliases pacman/paru/yay/cachyos
│   ├── electron-flags.conf           # Flags Wayland para apps Electron
│   └── code-flags.conf               # Flags Wayland para VS Code
├── tools/zen/                        # Backup/restore pessoal do Zen Browser
├── BAZZITE.md                        # Guia de adaptação e cópia seletiva para Bazzite
├── AUDIT_GIT.md                      # Auditoria local de repositórios (referência pessoal)
├── .zshrc                            # Configuração principal do Zsh
├── install.sh                        # Bootstrap automatizado (exclusivo CachyOS/Arch)
├── push_to_dots.sh                   # Sistema -> Repositório (autor)
├── apply_to_system.sh                # Repositório -> Sistema (autor)
└── README.md
```

---

## 4. Atalhos Principais (`binds.lua`)

### Aplicativos e Noctalia Shell

| Atalho | Ação |
|---|---|
| `SUPER + Return` | Abre o terminal (`kitty`) |
| `SUPER + B` | Abre o navegador (`zen-browser` / `zen` / Flatpak) |
| `SUPER + E` | Abre o gerenciador de arquivos (`nautilus --new-window`) |
| `SUPER + D` | Launcher do Noctalia (`noctalia msg panel-toggle launcher`) |
| `SUPER + ALT + D` | Alterna o Dock do Noctalia |
| `SUPER + C` | Central de controle do Noctalia |
| `SUPER + ,` | Configurações do Noctalia |
| `SUPER + V` | Histórico de clipboard (`/clip`) |
| `SUPER + .` | Seletor de emojis (`/emo`) |
| `ALT + Tab` / `ALT + SHIFT + Tab` | Window switcher do Noctalia |
| `SUPER + W` | Seletor de wallpaper (`panel-toggle wallpaper`) |
| `CTRL + ALT + W` | Wallpaper aleatório |
| `SUPER + /` | Visualizador de atalhos (`hyprbinds --gui`) |
| `SUPER + Space` / `SUPER + SHIFT + Space` | Alterna layout do teclado (`us` <-> `br`) |

### Captura de Tela e Sessão

| Atalho | Ação |
|---|---|
| `SUPER + S` / `Print` | Screenshot de região |
| `SUPER + CTRL + S` / `CTRL + Print` | Screenshot tela inteira |
| `SUPER + SHIFT + S` | Screenshot com anotação |
| `SUPER + Escape` | Bloquear tela (`noctalia msg session lock`) |
| `SUPER + ALT + K` | Bloquear e suspender |
| `SUPER + SHIFT + E` | Encerrar sessão Hyprland |

### Janelas, Workspaces e Layout Scrolling

| Atalho | Ação |
|---|---|
| `SUPER + Q` | Fechar janela |
| `SUPER + F` | Tela cheia |
| `SUPER + A` | Alternar flutuante |
| `SUPER + P` | Alternar pseudotiling |
| `SUPER + R` | Ciclar largura da coluna no layout `scrolling` (`0.22`, `0.50`, `0.78`, `1.0`) |
| `SUPER + Setas` ou `SUPER + H/J/K/L` | Mover foco |
| `SUPER + SHIFT + Setas/HJKL` | Mover janela |
| `SUPER + 1..5` | Ir para workspace 1..5 do monitor ativo (ou 6..10 no monitor externo) |
| `SUPER + O` / `SUPER + \`` | Alternar scratchpad (`special` workspace) |
| `SUPER + Tab` / `SUPER + SHIFT + Tab` | Overview de workspaces (requer plugin opcional `Hyprspace`) |
| `SUPER + Scroll` / `SUPER + U` / `SUPER + I` | Próximo/anterior workspace no monitor atual |

---

## 5. Uso no CachyOS (Autor)

### Instalação limpa (CachyOS / Arch)

```bash
sudo pacman -S --needed git
mkdir -p ~/github && cd ~/github
git clone https://github.com/gbntr/dotfiles.git
cd dotfiles
./install.sh
```

O `install.sh` valida se a distro é Arch/CachyOS, otimiza mirrors, instala pacotes base (`hyprland`, `noctalia`, `kitty`, `btop`, `neovim`, `zsh`, fontes e portais), copia as configurações e configura Oh My Zsh.

### Sincronização no dia a dia

| Comando | Direção | Ação |
|---|---|---|
| `./push_to_dots.sh` | Sistema -> Repo | Coleta as configs ativas (sem binários `.so`, backups ou arquivos locais do Noctalia) e mostra `git status --short`. Revise o diff para garantir que nenhum caminho local vazou antes de commitar. |
| `./apply_to_system.sh` | Repo -> Sistema | Copia `.config/` e `.zshrc` do repositório para `~/` e aplica permissões nos scripts. Em seguida, rode `hyprctl reload`. |

### Plugins opcionais (HyprGlass e Hyprspace)

Os plugins nativos do Hyprland são compilados localmente em `~/.config/hypr/plugins/` (não versionados no Git por serem binários grandes vinculados à ABI da versão instalada do Hyprland). No CachyOS:

```bash
~/.config/hypr/scripts/rebuild-hypr-plugins.sh --reload
# Opcional: instalar hook no pacman para recompilar automaticamente após updates do Hyprland
~/.config/hypr/scripts/install-pacman-hook.sh
```

Se os plugins não estiverem presentes ou os headers do Hyprland não existirem, o `hyprland.lua` ignora o carregamento silenciosamente e usa o blur nativo sem erros.
