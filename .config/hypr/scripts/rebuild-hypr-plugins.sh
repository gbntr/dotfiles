#!/usr/bin/env bash
set -euo pipefail

# Se executado como root (ex.: pacman hook), reexecuta como o usuário dono da config.
if [[ "$(id -u)" -eq 0 ]]; then
    TARGET_USER="${SUDO_USER:-$(stat -c '%U' "$0")}"
    TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
    exec runuser -u "$TARGET_USER" -- env \
        HOME="$TARGET_HOME" \
        USER="$TARGET_USER" \
        PATH=/usr/local/sbin:/usr/local/bin:/usr/bin:/bin \
        "$0" "$@"
fi

IF_NEEDED=0
DO_RELOAD=0
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --if-needed) IF_NEEDED=1 ;;
        --reload)    DO_RELOAD=1 ;;
        --force)     FORCE=1 ;;
        *)
            echo "Uso: $0 [--if-needed] [--reload] [--force]" >&2
            exit 2
            ;;
    esac
done

SRC_DIR="$HOME/.local/share/hypr-plugins-src"
PLUGINS_DIR="$HOME/.config/hypr/plugins"
ABI_FILE="$PLUGINS_DIR/.built-abi"
VERSION_H="/usr/include/hyprland/src/version.h"
LOG_FILE="$HOME/.cache/hyprland/plugin-rebuild.log"
LOCK_FILE="/tmp/hypr-plugins-rebuild.lock"

mkdir -p "$SRC_DIR" "$PLUGINS_DIR" "$(dirname "$LOG_FILE")"

exec 9>"$LOCK_FILE"
if ! flock -w 120 9; then
    echo "Timeout aguardando lock $LOCK_FILE" >&2
    exit 1
fi

current_abi() {
    if [[ ! -f "$VERSION_H" ]]; then
        return 1
    fi
    tr -d '\r' < "$VERSION_H" \
        | grep -E '^#define (GIT_COMMIT_HASH|AQUAMARINE_VERSION|HYPRLANG_VERSION|HYPRUTILS_VERSION|HYPRCURSOR_VERSION|HYPRGRAPHICS_VERSION)[[:space:]]' \
        | sed 's/[[:space:]]*$//' \
        | LC_ALL=C sort
}

plugins_healthy() {
    [[ -f "$PLUGINS_DIR/hyprglass.so" && -f "$PLUGINS_DIR/Hyprspace.so" && -f "$ABI_FILE" ]] || return 1
    local expected actual
    expected="$(current_abi)" || return 1
    actual="$(tr -d '\r' < "$ABI_FILE" | sed 's/[[:space:]]*$//')"
    [[ -n "$expected" && "$actual" == "$expected" ]] || return 1
    ! ldd "$PLUGINS_DIR/hyprglass.so" 2>/dev/null | grep -q "not found" || return 1
    ! ldd "$PLUGINS_DIR/Hyprspace.so" 2>/dev/null | grep -q "not found" || return 1
    return 0
}

if [[ "$IF_NEEDED" -eq 1 && "$FORCE" -eq 0 ]] && plugins_healthy; then
    echo "Plugins do Hyprland já estão atualizados para a ABI atual."
    exit 0
fi

# Redireciona stdout/stderr para o log mantendo saída no terminal
exec > >(tee -a "$LOG_FILE") 2>&1
echo "=== [$(date -Iseconds)] Iniciando rebuild dos plugins do Hyprland ==="

if [[ ! -f "$VERSION_H" ]]; then
    echo "ERRO: $VERSION_H não encontrado."
    exit 1
fi

HYPRLAND_COMMIT="$(tr -d '\r' < "$VERSION_H" | sed -nE 's/^#define[[:space:]]+GIT_COMMIT_HASH[[:space:]]+"([^"]+)".*/\1/p' | head -n 1)"
if [[ -z "$HYPRLAND_COMMIT" ]]; then
    echo "ERRO: não foi possível extrair GIT_COMMIT_HASH de $VERSION_H."
    exit 1
fi
echo "Hyprland commit alvo: $HYPRLAND_COMMIT"

extract_pinned_commit() {
    local repo="$1"
    local default_ref="$2"
    local toml_content=""

    if [[ "$default_ref" != "HEAD" ]]; then
        toml_content="$(git -C "$repo" show "$default_ref:hyprpm.toml" 2>/dev/null || true)"
    fi
    if [[ -z "$toml_content" && -f "$repo/hyprpm.toml" ]]; then
        toml_content="$(cat "$repo/hyprpm.toml")"
    fi
    [[ -n "$toml_content" ]] || return 0

    printf '%s\n' "$toml_content" \
        | grep -F "\"$HYPRLAND_COMMIT\"" \
        | sed -nE 's/.*"'"$HYPRLAND_COMMIT"'"[[:space:]]*,[[:space:]]*"([^"]+)".*/\1/p' \
        | head -n 1 || true
}

build_plugin() {
    local name="$1"
    local repo_url="$2"
    local so_name="$3"
    local build_cmd="$4"
    local repo="$SRC_DIR/$name"

    echo "--- Preparando $name ---"
    if [[ ! -d "$repo/.git" ]]; then
        rm -rf "$repo"
        GIT_TERMINAL_PROMPT=0 git clone "$repo_url" "$repo"
    else
        GIT_TERMINAL_PROMPT=0 git -C "$repo" fetch --all --tags --prune || true
    fi

    local default_ref=""
    default_ref="$(git -C "$repo" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)"
    if [[ -z "$default_ref" ]]; then
        if git -C "$repo" rev-parse --verify --quiet origin/main >/dev/null; then
            default_ref="origin/main"
        elif git -C "$repo" rev-parse --verify --quiet origin/master >/dev/null; then
            default_ref="origin/master"
        else
            default_ref="HEAD"
        fi
    fi

    local local_head
    local_head="$(git -C "$repo" rev-parse HEAD 2>/dev/null || true)"

    local pinned_commit=""
    pinned_commit="$(extract_pinned_commit "$repo" "$default_ref")"

    local -a candidates=()
    local -A seen=()
    local ref resolved
    for ref in "$pinned_commit" "$default_ref" "$local_head"; do
        [[ -n "$ref" ]] || continue
        resolved="$(git -C "$repo" rev-parse --verify --quiet "$ref" 2>/dev/null || true)"
        [[ -n "$resolved" ]] || continue
        if [[ -z "${seen[$resolved]:-}" ]]; then
            seen[$resolved]=1
            candidates+=("$ref")
        fi
    done

    for ref in "${candidates[@]}"; do
        echo "Tentando compilar $name na referência: $ref"
        git -C "$repo" checkout --force "$ref"
        git -C "$repo" clean -fdx

        if (cd "$repo" && eval "$build_cmd"); then
            if [[ -f "$repo/$so_name" ]] && ! ldd "$repo/$so_name" | grep -q "not found"; then
                install -m 755 "$repo/$so_name" "$PLUGINS_DIR/$so_name.tmp"
                mv -f "$PLUGINS_DIR/$so_name.tmp" "$PLUGINS_DIR/$so_name"
                echo "Sucesso ao compilar e instalar $so_name (ref: $ref)"
                return 0
            else
                echo "Falha na verificação de dependências (ldd) para $so_name em $ref"
            fi
        else
            echo "Falha de compilação para $name em $ref"
        fi
    done

    echo "ERRO: todas as tentativas falharam para $name."
    return 1
}

build_plugin "hyprglass" "https://github.com/hyprnux/hyprglass.git" "hyprglass.so" "make -j\"$(nproc)\""
build_plugin "Hyprspace" "https://github.com/KZDKM/Hyprspace.git" "Hyprspace.so" "make all"

current_abi > "$ABI_FILE"
echo "ABI gravada em $ABI_FILE"

if [[ "$DO_RELOAD" -eq 1 ]]; then
    if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        runtime_hypr_dir="/run/user/$(id -u)/hypr"
        if [[ -d "$runtime_hypr_dir" ]]; then
            latest_sig="$(ls -1t "$runtime_hypr_dir" 2>/dev/null | head -n 1 || true)"
            if [[ -n "$latest_sig" ]]; then
                export HYPRLAND_INSTANCE_SIGNATURE="$latest_sig"
            fi
        fi
    fi
    if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
        echo "Recarregando Hyprland (instância: $HYPRLAND_INSTANCE_SIGNATURE)..."
        loaded_plugins="$(hyprctl plugins 2>/dev/null || hyprctl plugin list 2>/dev/null || true)"
        if ! grep -qi "hyprglass" <<< "$loaded_plugins"; then
            hyprctl plugin load "$PLUGINS_DIR/hyprglass.so" >/dev/null 2>&1 || true
        fi
        if ! grep -qi "Hyprspace" <<< "$loaded_plugins"; then
            hyprctl plugin load "$PLUGINS_DIR/Hyprspace.so" >/dev/null 2>&1 || true
        fi
        hyprctl reload >/dev/null 2>&1 || true
    fi
fi

echo "=== [$(date -Iseconds)] Rebuild concluído com sucesso ==="
