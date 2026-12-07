# Guia de Adaptação para Bazzite (Fedora Atomic)

> **IMPORTANTE — NÃO COPIE TUDO!**
> Este repositório vem de uma máquina com **CachyOS (Arch Linux)**.
> **NÃO rode** `./install.sh` nem `./apply_to_system.sh` no Bazzite: eles assumem `pacman` e sobrescrevem suas configurações atuais. Use este repositório como **base seletiva**, copiando apenas as pastas úteis e adaptando ao seu hardware.

---

## 1. Pré-requisitos e realidade do Bazzite

Antes de copiar os arquivos, tenha em mente dois requisitos desta configuração:

1. **Hyprland 0.55+ com suporte a Lua (`hyprland.lua`)**:
   As configs deste repo usam a API nativa em Lua do Hyprland (`hl.config`, `hl.bind`, `hl.window_rule`, etc.) e **não** usam o arquivo legado `hyprland.conf`.
2. **Noctalia Shell v5 (`noctalia`)**:
   Usa o binário nativo do [Noctalia](https://github.com/noctalia-dev/noctalia) com `config.toml` e CLI `noctalia msg` (não a versão antiga em Quickshell/QML).

### Nota sobre Bazzite / Fedora Atomic (`rpm-ostree`)

O Bazzite é uma distro **imutável** baseada em Fedora Atomic (usa `rpm-ostree`, Flatpak e `ujust`, e não `dnf` nem `pacman`):

- **Hyprland + Noctalia no Bazzite:** A equipe do Bazzite recomenda evitar layering pesado de WMs inteiros via `rpm-ostree` se você não tiver experiência com resolução de conflitos em updates; as duas abordagens mais limpas são usar uma **imagem customizada do Universal Blue** já com Hyprland + Noctalia embutidos, ou testar/instalar cuidadosamente via `rpm-ostree` (com atenção a atualizações).
- **Apps em Flatpak:** Navegador (ex.: Zen Browser via `app.zen_browser.zen`), Spotify, etc. podem ficar no Flatpak normalmente. O `binds.lua` já tem fallback automático para `flatpak run app.zen_browser.zen`.
- **Utilitários de CLI** (como `neovim`, `ripgrep`, `fd`, `fzf`, `lsd`, `zoxide`, `btop`): no Bazzite podem ser instalados via **Homebrew (`brew`)** (já integrado ao Bazzite), **Distrobox** ou `rpm-ostree`.

---

## 2. O que copiar vs. O que NÃO copiar

| Item no repo | Copiar? | Motivo / Observação |
|---|---|---|
| `.config/hypr/` | **Sim (com ajustes)** | Base completa do Hyprland em Lua: atalhos, regras de janela, blur, layout scrolling/dwindle, workspaces por monitor e integração com Noctalia. Exige ajustar monitores e dispositivos. |
| `.config/noctalia/config.toml` | **Sim (com ajustes)** | Barra, dock (desativado por padrão), tela de bloqueio, atalhos de sessão, templates de tema dinâmico pelo wallpaper e widgets. |
| `.config/kitty/` | **Sim (recomendado)** | Terminal principal configurado nos atalhos (`SUPER + Return`), com transparência e tema dinâmico do Noctalia (`themes/noctalia.conf`). |
| `.config/alacritty/` | **Opcional** | Config pronta com tema do Noctalia (`themes/noctalia.toml`), caso prefira Alacritty. |
| `.config/btop/` | **Opcional** | Monitor de sistema já apontando para `color_theme = "noctalia"`. |
| `.config/gtk-3.0/` e `.config/gtk-4.0/` | **Sim (recomendado)** | Deixa apps GTK (`nautilus`, etc.) e fundo do Nautilus harmonizados com as cores do Noctalia (`adw-gtk3` + `noctalia.css`). |
| `.config/qt5ct/` e `.config/qt6ct/` | **Opcional** | Paleta do Noctalia para apps Qt5/Qt6 (exige `qt6ct` instalado e ajuste de caminho se necessário). |
| `.config/electron-flags.conf` e `.config/code-flags.conf` | **Opcional** | Flags para apps Electron e VS Code rodarem nativamente em Wayland (`--ozone-platform-hint=auto`). |
| `.config/nvim/` | **Opcional** | Config completa de Neovim em Lua (`lazy.nvim`), caso use Neovim. |
| `.config/zsh/` e `.zshrc` | **NÃO copiar cego** | `.config/zsh/arch_aliases.zsh` é **exclusivo de Arch/CachyOS** (`pacman`/`yay`/`paru`). O `.zshrc` também contém aliases de Arch, `.NET` e `fixpad` específico de Dell. Use só como referência se quiser. |
| `install.sh` / `apply_to_system.sh` / `push_to_dots.sh` | **NÃO rodar** | Exclusivos do CachyOS/autor. |
| `.config/hypr/scripts/install-pacman-hook.sh` | **NÃO rodar** | Hook exclusivo do `pacman` (Arch). |
| `tools/zen/` | **NÃO copiar** | Backup pessoal do navegador Zen do autor. |
| `AUDIT_GIT.md` | **NÃO copiar** | Relatório pessoal dos repositórios da máquina do autor. |

---

## 3. Passo a passo de cópia seletiva

Clone o repositório em uma pasta separada (ex.: `~/Downloads/dotfiles` ou `~/github/dotfiles`) e faça **backup antes** de qualquer coisa que você já tenha em `~/.config`:

```bash
git clone https://github.com/gbntr/dotfiles.git ~/dotfiles-base
```

### Backup rápido do que você já tiver

```bash
mkdir -p ~/.config-backup
for d in hypr noctalia kitty alacritty btop gtk-3.0 gtk-4.0 qt5ct qt6ct nvim; do
    [ -e "$HOME/.config/$d" ] && cp -a "$HOME/.config/$d" ~/.config-backup/
done
```

### Copiando o núcleo (Hyprland + Noctalia + Kitty + GTK)

```bash
mkdir -p ~/.config

# Obrigatórios para a base do desktop
cp -r ~/dotfiles-base/.config/hypr ~/.config/
cp -r ~/dotfiles-base/.config/noctalia ~/.config/
cp -r ~/dotfiles-base/.config/kitty ~/.config/
cp -r ~/dotfiles-base/.config/gtk-3.0 ~/.config/
cp -r ~/dotfiles-base/.config/gtk-4.0 ~/.config/
chmod +x ~/.config/hypr/scripts/*.sh
```

### Copiando os opcionais que quiser

```bash
# Escolha apenas os que você usa:
cp -r ~/dotfiles-base/.config/alacritty ~/.config/
cp -r ~/dotfiles-base/.config/btop ~/.config/
cp -r ~/dotfiles-base/.config/qt5ct ~/.config/
cp -r ~/dotfiles-base/.config/qt6ct ~/.config/
cp -r ~/dotfiles-base/.config/nvim ~/.config/
cp ~/dotfiles-base/.config/electron-flags.conf ~/.config/
cp ~/dotfiles-base/.config/code-flags.conf ~/.config/
```

---

## 4. Checklist obrigatório de adaptação pós-cópia

Depois de copiar, ajuste os pontos abaixo antes (ou logo depois) de entrar na sessão:

### 1) Monitores e Workspaces (`~/.config/hypr/hyprland.lua` e `binds.lua`)

- Rode `hyprctl monitors` para ver o nome exato das suas saídas (ex.: `DP-1`, `HDMI-A-1`, `eDP-1`) e taxas de atualização.
- No arquivo `~/.config/hypr/hyprland.lua`:
  - Ajuste as resoluções/posições e **remova** o bloco `desc:AOC FHD LCD 0x01010101` (que força espelhamento de um monitor específico do autor).
  - **Importante se você usa Desktop (sem tela `eDP-1` de notebook):** as funções `get_external_monitor()` / `apply_workspace_rules()` em `hyprland.lua` e `get_ws(num)` em `binds.lua` usam `"eDP-1"` como monitor primário (workspaces 1..5) e jogam 6..10 para qualquer outro monitor. Em um desktop sem `eDP-1`, troque `"eDP-1"` pelo nome do seu monitor principal (ou simplifique para workspaces normais `1..10`).

### 2) Teclado, Mouse e Touchpad (`~/.config/hypr/input.lua`)

- Verifique `kb_layout` e `kb_variant`:
  - Atualmente está `kb_layout = "us,br"` e `kb_variant = "altgr-intl,thinkpad"`.
  - Se o seu teclado for ABNT2 puro, use `kb_layout = "br"` e `kb_variant = "abnt2"` (ou deixe só `"us"` / `"us,br"` com variante `""`).
- Remova ou adapte os dois blocos `hl.device(...)` no final de `input.lua`: eles configuram um mouse `logitech-g305-1` e um touchpad `synps/2-synaptics-touchpad` específicos do autor. Rode `hyprctl devices` para ver os nomes dos seus dispositivos, se quiser regras por dispositivo.

### 3) Aplicativos padrão (`~/.config/hypr/binds.lua` e `~/.config/noctalia/config.toml`)

- No início de `~/.config/hypr/binds.lua`, confira:
  - `terminal = "kitty"`
  - `fileManager = "nautilus --new-window"` — **se você usa Bazzite KDE**, troque para `"dolphin"` (ou instale o Nautilus); se usa **Bazzite GNOME**, `nautilus` já vem instalado.
  - `browserCmd` — já tenta `zen-browser`, `zen` e `flatpak run app.zen_browser.zen`; se usar outro navegador (ex.: Firefox/Brave), troque o comando aqui.
- Em `~/.config/noctalia/config.toml`, confira `[dock]` -> `pinned` (`kitty`, `org.gnome.Nautilus`, `app.zen_browser.zen`, `com.spotify.Client`) se for ativar o dock (`enabled = true`).

### 4) Escala, leitor de digital e pasta de screenshots (`~/.config/noctalia/config.toml`)

- `ui_scale = 1.20` e `[bar.default] scale = 1.10`: ajuste se achar a barra/textos grandes demais no seu monitor.
- `[lockscreen] fingerprint = true`: mude para `false` se o seu PC não tiver leitor biométrico.
- `[shell.screenshot] directory = "~/Pictures/Screenshots"`: garanta que a pasta existe (`mkdir -p ~/Pictures/Screenshots`) ou mude para `~/Imagens/Capturas de tela` se seu sistema estiver em português.

### 5) Tema Qt, ícones e fontes

- **Fontes:** `kitty.conf` usa `JetBrains Mono`. Instale uma Nerd Font (ex.: `JetBrainsMono Nerd Font`) em `~/.local/share/fonts/` e rode `fc-cache -fv` para os ícones no terminal, Neovim e Noctalia renderizarem corretamente.
- **Ícones e tema GTK:** `hyprland.lua`, `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini` e `qt6ct.conf` apontam para `kora` (ícones) e `adw-gtk3` (GTK). Se não tiver o pacote de ícones `kora` instalado em `~/.local/share/icons/`, instale-o ou troque para `Papirus` / `Adwaita` / `breeze`.
- **Qt6ct:** `~/.config/qt6ct/qt6ct.conf` usa `/home/$USER/.config/qt6ct/colors/noctalia.conf`. Se algum app Qt ignorar o esquema, abra o `qt6ct` graficamente e selecione a paleta `noctalia` novamente para gravar o caminho expandido.

### 6) Plugins do Hyprland (`HyprGlass` e `Hyprspace`) — 100% opcionais

- Os arquivos `hyprglass.lua` e `hyprspace.lua` configuram o efeito *Liquid Glass* (HyprGlass) e o *Overview* de workspaces (`SUPER + Tab`, Hyprspace).
- **Os binários `.so` não vêm no repositório**, e o `hyprland.lua` só tenta carregar/compilar se os plugins e os headers `/usr/include/hyprland/src/version.h` existirem.
- No Bazzite, sem esses plugins compilados, o Hyprland inicia normalmente sem erro e usa o **blur nativo** configurado em `look.lua`. O único atalho que não faz nada sem o Hyprspace é `SUPER + Tab`.

### 7) GPU NVIDIA (se aplicável)

- Se o seu PC tiver GPU NVIDIA, você pode precisar adicionar variáveis de ambiente no `~/.config/hypr/hyprland.lua` (ex.: `hl.env("GBM_BACKEND", "nvidia-drm")`, `hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")`, `hl.env("LIBVA_DRIVER_NAME", "nvidia")`) seguindo a [wiki oficial do Hyprland para NVIDIA](https://wiki.hypr.land/Nvidia/).
