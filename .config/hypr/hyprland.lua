-- ============================================================================
-- Hyprland (Lua, 0.55+): arquivo central
-- Compatível com o MacShell (https://github.com/0-ss/MacShell).
-- Docs: https://wiki.hypr.land/configuring/
-- Módulos (mesma pasta): input, look, rules, binds, autostart
-- ============================================================================

-- Monitores (detecção automática; ajuste com `hyprctl monitors`)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Ambiente
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.config({
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
})

require("input")
require("look")
require("rules")
require("binds")
require("autostart")
