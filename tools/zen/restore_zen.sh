#!/usr/bin/env bash
# Restaura tools/zen/zen_profile_backup.tar.gz na instalação do Zen no CachyOS.
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARCHIVE="$SCRIPT_DIR/zen_profile_backup.tar.gz"
[ -f "$ARCHIVE" ] || { echo "ERRO: $ARCHIVE não encontrado" >&2; exit 1; }

# Destino: Flatpak se instalado; senão instalação nativa (zen-browser-bin do AUR -> ~/.zen)
if command -v flatpak >/dev/null 2>&1 && flatpak list --app 2>/dev/null | grep -q app.zen_browser.zen; then
    ZEN_ROOT="$HOME/.var/app/app.zen_browser.zen/.zen"
else
    ZEN_ROOT="$HOME/.zen"
fi

if pgrep -x -i -f 'zen-bin|zen-browser|/app/zen' >/dev/null 2>&1; then
    echo "ERRO: feche o Zen antes de restaurar" >&2
    exit 1
fi

echo "==> Restaurando em: $ZEN_ROOT"
mkdir -p "$ZEN_ROOT"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
tar -C "$TMP" -xzf "$ARCHIVE"
PROFILE_REL="$(cat "$TMP/DEFAULT_PROFILE")"
[ -d "$TMP/$PROFILE_REL" ] || { echo "ERRO: backup inconsistente" >&2; exit 1; }

# Idempotência: guarda perfil existente antes de sobrescrever
if [ -d "$ZEN_ROOT/$PROFILE_REL" ]; then
    BK="$ZEN_ROOT/$PROFILE_REL.pre-restore.$(date +%Y%m%d%H%M%S)"
    echo "==> Perfil existente movido para: $BK"
    mv "$ZEN_ROOT/$PROFILE_REL" "$BK"
fi
cp -a "$TMP/$PROFILE_REL" "$ZEN_ROOT/$PROFILE_REL"

# profiles.ini limpo (sem seções [Install*], que dependem do caminho de instalação antigo)
cat > "$ZEN_ROOT/profiles.ini" <<INI
[Profile0]
Name=Default (release)
IsRelative=1
Path=$PROFILE_REL
Default=1

[General]
StartWithLastProfile=1
Version=2
INI
rm -f "$ZEN_ROOT/installs.ini"

echo "==> Zen restaurado. Abertas as abas/sessões e extensões do backup."
