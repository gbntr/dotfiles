#!/usr/bin/env bash
# Faz backup do perfil padrão do Zen Browser para tools/zen/zen_profile_backup.tar.gz
# Exclui caches, storage de sites e credenciais (cookies, logins.db, key4.db).
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$SCRIPT_DIR/zen_profile_backup.tar.gz"

# Localiza a raiz do Zen (Flatpak ou instalação nativa)
CANDIDATES=(
    "$HOME/.var/app/app.zen_browser.zen/.zen"
    "$HOME/.zen"
)
ZEN_ROOT=""
for c in "${CANDIDATES[@]}"; do
    if [ -f "$c/profiles.ini" ]; then ZEN_ROOT="$c"; break; fi
done
[ -n "$ZEN_ROOT" ] || { echo "ERRO: perfil do Zen não encontrado em ${CANDIDATES[*]}" >&2; exit 1; }

# Perfil padrão da instalação (seção [Install*]); fallback: Default=1 em [ProfileN]
PROFILE_REL="$(awk -F= '/^\[Install/{i=1;next} /^\[/{i=0} i&&$1=="Default"{print $2; exit}' "$ZEN_ROOT/profiles.ini")"
if [ -z "$PROFILE_REL" ]; then
    PROFILE_REL="$(awk -F= '/^\[Profile/{p=1;path=""} p&&$1=="Path"{path=$2} p&&$1=="Default"&&$2=="1"{print path; exit}' "$ZEN_ROOT/profiles.ini")"
fi
[ -n "$PROFILE_REL" ] && [ -d "$ZEN_ROOT/$PROFILE_REL" ] || { echo "ERRO: perfil padrão não identificado" >&2; exit 1; }

echo "==> Zen root: $ZEN_ROOT"
echo "==> Perfil:   $PROFILE_REL"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
printf '%s\n' "$PROFILE_REL" > "$STAGE/DEFAULT_PROFILE"

tar -C "$ZEN_ROOT" -czf "$OUT" \
    --warning=no-file-changed \
    --exclude="$PROFILE_REL/storage" \
    --exclude="$PROFILE_REL/cache2" \
    --exclude="$PROFILE_REL/startupCache" \
    --exclude="$PROFILE_REL/crashes" \
    --exclude="$PROFILE_REL/minidumps" \
    --exclude="$PROFILE_REL/datareporting" \
    --exclude="$PROFILE_REL/gmp*" \
    --exclude="$PROFILE_REL/safebrowsing" \
    --exclude="$PROFILE_REL/cookies.sqlite*" \
    --exclude="$PROFILE_REL/logins.json" \
    --exclude="$PROFILE_REL/logins.db*" \
    --exclude="$PROFILE_REL/key4.db" \
    --exclude="$PROFILE_REL/lock" \
    --exclude="$PROFILE_REL/.parentlock" \
    --exclude="$PROFILE_REL/parent.lock" \
    profiles.ini "$PROFILE_REL" \
    -C "$STAGE" DEFAULT_PROFILE || [ $? -eq 1 ]

echo "==> Backup criado: $OUT ($(du -h "$OUT" | cut -f1))"
