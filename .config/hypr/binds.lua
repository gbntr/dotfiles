-- Atalhos (portados do MangoWM) + atalhos do MacShell

local mainMod     = "SUPER"
local terminal    = "kitty"
local fileManager = "nautilus --new-window"
local browserCmd  = "command -v zen-browser >/dev/null 2>&1 && zen-browser || (command -v zen >/dev/null 2>&1 && zen || flatpak run app.zen_browser.zen)"
local qs          = "qs -c MacShell ipc call "
local lock        = "sh ~/.config/quickshell/MacLock/lock-via-ipc.sh"

-- Aplicativos e MacShell
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browserCmd))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd(qs .. "spotlight clipboard"))
hl.bind(mainMod .. " + period", hl.dsp.exec_cmd(qs .. "spotlight emoji"))
hl.bind("ALT + TAB",            hl.dsp.exec_cmd(qs .. "switcher next"))
hl.bind("ALT + SHIFT + TAB",    hl.dsp.exec_cmd(qs .. "switcher prev"))
hl.bind("CTRL + ALT + W",       hl.dsp.exec_cmd(qs .. "wallpapers toggle"))

-- Capturas de tela (picker do MacShell)
hl.bind(mainMod .. " + S",          hl.dsp.exec_cmd(qs .. "screenshot region"))
hl.bind(mainMod .. " + CTRL + S",   hl.dsp.exec_cmd(qs .. "screenshot screen"))
hl.bind(mainMod .. " + SHIFT + S",  hl.dsp.exec_cmd(qs .. "screenshot window"))
hl.bind("PRINT",                    hl.dsp.exec_cmd(qs .. "screenshot region"))
hl.bind("CTRL + PRINT",             hl.dsp.exec_cmd(qs .. "screenshot screen"))

-- Sessão (MacLock)
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd(lock))
hl.bind(mainMod .. " + ALT + K", hl.dsp.exec_cmd(lock .. " && systemctl suspend"))
hl.bind(mainMod .. " + SHIFT + P", function()
    hl.timer(function()
        hl.dispatch(hl.dsp.dpms({ action = "disable" }))
    end, { timeout = 500, type = "oneshot" })
end)
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(
    "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Janelas
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + A", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))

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

-- Workspaces 1..10: ir, enviar (seguindo) e enviar silenciosamente
for i = 1, 10 do
    local key = i % 10 -- 10 -> tecla 0
    hl.bind(mainMod .. " + " .. key,                hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,        hl.dsp.window.move({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. key,         hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Workspace anterior/próximo
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + CTRL + h",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + l",     hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + I",            hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + U",            hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))

-- Mouse: mover/redimensionar com SUPER + botão
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimídia (funciona com a tela bloqueada)
local rl = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), rl)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), rl)
hl.bind(mainMod .. " + Prior",   hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), rl)
hl.bind(mainMod .. " + Next",    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), rl)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl --class=backlight set +5%"), rl)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl --class=backlight set 5%-"), rl)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind(mainMod .. " + CTRL + space", hl.dsp.exec_cmd("playerctl play-pause"))
