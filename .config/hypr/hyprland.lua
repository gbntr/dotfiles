-- ============================================================================
-- Hyprland (Lua, 0.55+): arquivo central
-- Compatível com o Noctalia Shell (https://github.com/noctalia-dev/noctalia).
-- Docs: https://wiki.hypr.land/configuring/
-- Módulos (mesma pasta): input, look, rules, binds, autostart
-- ============================================================================

-- Ajuste para seus monitores (rode 'hyprctl monitors'). Em desktop sem eDP-1, adapte também get_external_monitor()/apply_workspace_rules() abaixo e get_ws() em binds.lua.
-- Monitores (ambos 1080p nativos com escala 1.0)
-- Regras específicas por ID/descrição (desc:) devem vir DEPOIS das regras por porta,
-- pois o Hyprland avalia as regras de baixo para cima (a última que casa vence).
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = "1.0",
})
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "1920x0",
    scale    = "1.0",
})
hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@60",
    position = "1920x0",
    scale    = "1.0",
})
-- Espelhamento salvo exclusivamente para este monitor (AOC FHD LCD 0x01010101)
hl.monitor({
    output   = "desc:AOC FHD LCD 0x01010101",
    mode     = "1920x1080@60",
    position = "0x0",
    scale    = "1.0",
    mirror   = "eDP-1",
})
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1.0",
})

-- Ambiente
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QS_ICON_THEME", "kora")

hl.config({
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})

-- Workspaces fixos por monitor:
-- 1..5 (eDP-1) e 6..10 (Monitor Secundário, se conectado)
-- Ambos exibem e se comportam como workspaces 1..5 (independentes em cada tela)
-- 1..3 usam layout scrolling e 4..5 usam layout dwindle (padrão do Hyprland)
local function get_external_monitor()
    local mons = hl.get_monitors() or {}
    for _, m in ipairs(mons) do
        if m.name and m.name ~= "eDP-1" and not m.is_mirror then
            return m.name
        end
    end
    return nil
end

local function apply_workspace_rules(ext_name)
    local target_ext = ext_name or get_external_monitor()

    -- Workspaces 1..5 no monitor principal (eDP-1)
    for i = 1, 5 do
        local layout_name = (i >= 1 and i <= 3) and "scrolling" or "dwindle"
        hl.workspace_rule({
            workspace    = tostring(i),
            monitor      = "eDP-1",
            default      = (i == 1),
            layout       = layout_name,
            persistent   = true,
            default_name = tostring(i),
        })
    end

    -- Workspaces 6..10: apenas persistentes se houver segundo monitor conectado
    if target_ext then
        for i = 6, 10 do
            local rel = i - 5
            local layout_name = (rel >= 1 and rel <= 3) and "scrolling" or "dwindle"
            hl.workspace_rule({
                workspace    = tostring(i),
                monitor      = target_ext,
                default      = (i == 6),
                layout       = layout_name,
                persistent   = true,
                default_name = tostring(rel),
            })
            pcall(function()
                hl.dispatch(hl.dsp.workspace.rename({ workspace = tostring(i), name = tostring(rel) }))
            end)
        end
    else
        -- Sem monitor externo: desativar persistência dos workspaces 6..10
        for i = 6, 10 do
            hl.workspace_rule({
                workspace  = tostring(i),
                persistent = false,
            })
        end
    end

    -- Garantir que antigos workspaces 11..20 não fiquem persistentes
    for i = 11, 20 do
        hl.workspace_rule({
            workspace  = tostring(i),
            persistent = false,
        })
    end
end

apply_workspace_rules()

hl.on("monitor.added", function(m)
    if m and m.name and m.name ~= "eDP-1" and not m.is_mirror then
        apply_workspace_rules(m.name)
    end
end)

hl.on("monitor.removed", function()
    apply_workspace_rules()
end)

require("input")
require("look")

-- Verificação de ABI em Lua pura antes de carregar plugins nativos:
-- evita avisos na inicialização após atualizações do sistema e aciona rebuild automático se necessário.
local function read_current_abi()
    local f = io.open("/usr/include/hyprland/src/version.h", "r")
    if not f then return nil end
    local keys = {
        GIT_COMMIT_HASH      = true,
        AQUAMARINE_VERSION   = true,
        HYPRLANG_VERSION     = true,
        HYPRUTILS_VERSION    = true,
        HYPRCURSOR_VERSION   = true,
        HYPRGRAPHICS_VERSION = true,
    }
    local lines = {}
    for line in f:lines() do
        local clean = line:gsub("\r", ""):gsub("%s+$", "")
        local key = clean:match("^#define%s+([A-Z0-9_]+)%s")
        if key and keys[key] then
            lines[#lines + 1] = clean
        end
    end
    f:close()
    if #lines == 0 then return nil end
    table.sort(lines)
    return table.concat(lines, "\n")
end

local home = os.getenv("HOME") or ""

local function read_built_abi()
    local f = io.open(home .. "/.config/hypr/plugins/.built-abi", "r")
    if not f then return nil end
    local content = f:read("*a")
    f:close()
    if not content then return nil end
    return content:gsub("\r", ""):gsub("%s+$", "")
end

local current_abi    = read_current_abi()
local built_abi      = read_built_abi()
local plugins_dir    = home .. "/.config/hypr/plugins"
local rebuild_script = home .. "/.config/hypr/scripts/rebuild-hypr-plugins.sh"

if current_abi and built_abi and current_abi == built_abi then
    pcall(hl.plugin.load, plugins_dir .. "/hyprglass.so")
    pcall(hl.plugin.load, plugins_dir .. "/Hyprspace.so")
elseif current_abi then
    -- Só tenta rebuild automático se os headers do Hyprland (/usr/include/hyprland/src/version.h)
    -- e o script de rebuild existirem (evita falhas em sistemas sem plugins compilados, como Bazzite).
    local rf = io.open(rebuild_script, "r")
    if rf then
        rf:close()
        local rebuild_scheduled = false
        hl.on("hyprland.start", function()
            if rebuild_scheduled then return end
            rebuild_scheduled = true
            hl.exec_cmd(rebuild_script .. " --if-needed --reload")
        end)
    end
end

require("hyprglass")
require("hyprspace")
require("rules")
require("binds")
require("autostart")

-- For Noctalia Color templates
require("noctalia").apply_theme()
