-- Atalhos (portados do MangoWM) + atalhos do Noctalia Shell

local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "nautilus --new-window"
local browserCmd  = "command -v zen-browser >/dev/null 2>&1 && zen-browser || (command -v zen >/dev/null 2>&1 && zen || flatpak run app.zen_browser.zen)"
local noctalia    = "noctalia msg "

-- Aplicativos e Noctalia Shell
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browserCmd))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
hl.bind(mainMod .. " + ALT + D",hl.dsp.exec_cmd(noctalia .. "dock-toggle"))
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))
hl.bind(mainMod .. " + C",      hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center"))
hl.bind(mainMod .. " + comma",  hl.dsp.exec_cmd(noctalia .. "settings-toggle"))
hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher /clip"))
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher /emo"))
hl.bind("ALT + TAB",            hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind("ALT + SHIFT + TAB",    hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind(mainMod .. " + W",          hl.dsp.exec_cmd(noctalia .. "panel-toggle wallpaper"))
hl.bind(mainMod .. " + slash",      hl.dsp.exec_cmd("hyprbinds --gui"))
hl.bind("CTRL + ALT + W",           hl.dsp.exec_cmd(noctalia .. "wallpaper-random"))

-- Capturas de tela (Noctalia)
hl.bind(mainMod .. " + S",          hl.dsp.exec_cmd(noctalia .. "screenshot-region"))
hl.bind(mainMod .. " + CTRL + S",   hl.dsp.exec_cmd(noctalia .. "screenshot-fullscreen"))
hl.bind(mainMod .. " + SHIFT + S",  hl.dsp.exec_cmd(noctalia .. "screenshot-annotate"))
hl.bind("PRINT",                    hl.dsp.exec_cmd(noctalia .. "screenshot-region"))
hl.bind("CTRL + PRINT",             hl.dsp.exec_cmd(noctalia .. "screenshot-fullscreen"))

-- Sessão (Noctalia)
hl.bind(mainMod .. " + Escape",  hl.dsp.exec_cmd(noctalia .. "session lock"))
hl.bind(mainMod .. " + ALT + K", hl.dsp.exec_cmd(noctalia .. "session lock-and-suspend"))
hl.bind(mainMod .. " + SHIFT + P", function()
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "disable" }))
    end, { timeout = 500, type = "oneshot" })
end)
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(
    "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"))

-- Janelas
local window_state = require("window_state")
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + A", window_state.toggle_float)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))

-- Redimensionamento de colunas no layout scrolling (.22, .5, .78, 1.0)
local col_sizes = { 0.22, 0.50, 0.78, 1.0 }
local win_size_idx = {}
local manually_resized = {}

local browser_classes = {
    "zen", "firefox", "chrome", "chromium", "brave", "edge", "opera", "vivaldi", "thorium", "floorp", "librewolf", "tor-browser"
}

local function is_browser_window(win)
    if not win or not win.class then return false end
    local cls = string.lower(win.class)
    for _, b in ipairs(browser_classes) do
        if string.find(cls, b) then
            return true
        end
    end
    return false
end

local function resize_scrolling_window()
    local win = hl.get_active_window()
    if not win then return end

    local id = tostring(win.address or win.pid or "active")
    manually_resized[id] = true

    local cur = win_size_idx[id]
    if not cur then
        if is_browser_window(win) then
            cur = 4 -- navegadores iniciam em 1.0 (coluna 100, index 4)
        else
            cur = 2 -- outras janelas iniciam em 0.5 (index 2)
        end
    end

    local next_idx = (cur % #col_sizes) + 1
    win_size_idx[id] = next_idx

    local target = col_sizes[next_idx]
    hl.dispatch(hl.dsp.layout("colresize " .. tostring(target)))
end

hl.bind(mainMod .. " + R", resize_scrolling_window)

-- Garantir que os navegadores fiquem sempre com coluna 100 (1.0) quando não alterados manualmente
local function ensure_browser_fullwidth(win)
    if not win or win.floating or not is_browser_window(win) then return end
    local id = tostring(win.address or win.pid or "active")
    if not manually_resized[id] then
        win_size_idx[id] = 4
        pcall(hl.dispatch, hl.dsp.layout("colresize 1.0"))
    end
end

hl.on("window.active", ensure_browser_fullwidth)
hl.on("window.open", ensure_browser_fullwidth)
hl.on("window.close", function(win)
    if win then
        local id = tostring(win.address or win.pid or "active")
        win_size_idx[id] = nil
        manually_resized[id] = nil
    end
end)

-- Foco e movimento: setas e hjkl
local dirs = {
    { key = "left",  vim = "h", dir = "left"  },
    { key = "right", vim = "l", dir = "right" },
    { key = "up",    vim = "k", dir = "up"    },
    { key = "down",  vim = "j", dir = "down"  },
}
for _, d in ipairs(dirs) do
    for _, k in ipairs({ d.key, d.vim }) do
        hl.bind(mainMod .. " + " .. k,            hl.dsp.focus({ direction = d.dir }))
        hl.bind(mainMod .. " + SHIFT + " .. k,    hl.dsp.window.move({ direction = d.dir }))
    end
end

-- Mover janela entre monitores
hl.bind(mainMod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ monitor = "r" }))
hl.bind(mainMod .. " + CTRL + SHIFT + h",     hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + CTRL + SHIFT + l",     hl.dsp.window.move({ monitor = "r" }))

-- Redimensionar
hl.bind(mainMod .. " + minus",         hl.dsp.window.resize({ x = -50, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + equal",         hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.resize({ x = 0,   y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }), { repeating = true })

-- Workspaces independentes por monitor (Estilo macOS Spaces: 1..5 em cada tela)
-- eDP-1: Workspaces 1..5 | Segundo monitor: Workspaces 6..10 (nomeados e exibidos como 1..5)
local function get_ws(num)
    local m = hl.get_active_monitor()
    if m and (m.name ~= "eDP-1" or (m.id and m.id ~= 0)) then
        return num + 5
    else
        return num
    end
end

for i = 1, 5 do
    local key = i
    hl.bind(mainMod .. " + " .. key, function()
        hl.dispatch(hl.dsp.focus({ workspace = get_ws(i) }))
    end)
    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = get_ws(i) }))
    end)
    hl.bind(mainMod .. " + CTRL + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = get_ws(i), follow = false }))
    end)
end

-- Workspace Especial (Scratchpad - fora da listagem do overview e ciclo normal)
-- Alternar exibição do workspace especial
hl.bind(mainMod .. " + O",             hl.dsp.workspace.toggle_special())
hl.bind(mainMod .. " + grave",         hl.dsp.workspace.toggle_special())
-- Mover janela ativa para o workspace especial (e seguir)
hl.bind(mainMod .. " + SHIFT + O",     hl.dsp.window.move({ workspace = "special" }))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special" }))
-- Mover janela ativa para o workspace especial silenciosamente (sem trocar foco)
hl.bind(mainMod .. " + CTRL + O",      hl.dsp.window.move({ workspace = "special", follow = false }))
hl.bind(mainMod .. " + CTRL + grave",  hl.dsp.window.move({ workspace = "special", follow = false }))

-- Visão Geral (Hyprspace Overview)
hl.bind(mainMod .. " + Tab", function()
    if hl.plugin and hl.plugin.overview then
        hl.plugin.overview.toggle()
    end
end)
hl.bind(mainMod .. " + SHIFT + Tab", function()
    if hl.plugin and hl.plugin.overview then
        hl.plugin.overview.toggle("all")
    end
end)

-- Workspace anterior/próximo no monitor atual
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + CTRL + h",     hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + CTRL + l",     hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + I",            hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + U",            hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_up",     hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + mouse_down",   hl.dsp.focus({ workspace = "m+1" }))

-- Mouse: mover/redimensionar com SUPER + botão
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimídia (funciona com a tela bloqueada)
local rl = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(noctalia .. "volume-up"), rl)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(noctalia .. "volume-down"), rl)
hl.bind(mainMod .. " + Prior",     hl.dsp.exec_cmd(noctalia .. "volume-up"), rl)
hl.bind(mainMod .. " + Page_Up",   hl.dsp.exec_cmd(noctalia .. "volume-up"), rl)
hl.bind(mainMod .. " + KP_Prior",  hl.dsp.exec_cmd(noctalia .. "volume-up"), rl)
hl.bind(mainMod .. " + Next",      hl.dsp.exec_cmd(noctalia .. "volume-down"), rl)
hl.bind(mainMod .. " + Page_Down", hl.dsp.exec_cmd(noctalia .. "volume-down"), rl)
hl.bind(mainMod .. " + KP_Next",   hl.dsp.exec_cmd(noctalia .. "volume-down"), rl)
hl.bind(mainMod .. " + Delete",    hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })
hl.bind(mainMod .. " + KP_Delete", hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })
hl.bind(mainMod .. " + Home",      hl.dsp.exec_cmd(noctalia .. "mic-mute"), { locked = true })
hl.bind(mainMod .. " + KP_Home",   hl.dsp.exec_cmd(noctalia .. "mic-mute"), { locked = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd(noctalia .. "mic-mute"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctalia .. "brightness-up"), rl)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctalia .. "brightness-down"), rl)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind(mainMod .. " + CTRL + space", hl.dsp.exec_cmd("playerctl play-pause"))
