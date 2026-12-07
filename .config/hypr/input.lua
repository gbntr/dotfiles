-- Entrada: teclado e touchpad (portado do MangoWM)

hl.config({
    input = {
        kb_layout  = "us,br",
        kb_variant = "altgr-intl,thinkpad",
        kb_options = "",

        repeat_rate  = 50,
        repeat_delay = 250,

        follow_mouse  = 1,
        sensitivity   = 0.0,
        accel_profile = "flat",

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            tap_and_drag         = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor        = 1.1,
        },
    },

    gestures = {
        workspace_swipe_distance                 = 160,
        workspace_swipe_cancel_ratio             = 0.25,
        workspace_swipe_min_speed_to_force       = 12,
        workspace_swipe_direction_lock           = true,
        workspace_swipe_direction_lock_threshold = 5,
        scrolling = {
            move_snap_to_grid = true,
            move_snap_cursor  = true,
        },
    },
})

-- Dispositivos específicos do hardware do autor (remova ou adapte com `hyprctl devices`)
-- Configuração específica do mouse Logitech G305 (perfil flat e sensibilidade neutra)
hl.device({
    name          = "logitech-g305-1",
    sensitivity   = 0.0,
    accel_profile = "flat",
})

-- Configuração específica do touchpad Synaptics (padrão macOS: dinâmico/acelerado, ágil e natural)
hl.device({
    name          = "synps/2-synaptics-touchpad",
    sensitivity   = 0.65,
    accel_profile = "adaptive",
    natural_scroll = true,
    tap_to_click   = true,
})

-- Gestos do touchpad:
-- 3 dedos: rolar/alternar entre janelas (layout scrolling)
-- 4 dedos: alternar de workspaces
hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move", scale = 8.0 })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace",   scale = 1.2 })
