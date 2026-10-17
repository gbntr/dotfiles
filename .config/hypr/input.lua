-- Entrada: teclado e touchpad (portado do MangoWM)

hl.config({
    input = {
        kb_layout  = "us,br",
        kb_variant = "altgr-intl,thinkpad",
        kb_options = "",

        repeat_rate  = 50,
        repeat_delay = 250,

        follow_mouse  = 1,
        sensitivity   = 0,
        accel_profile = "adaptive",

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            tap_and_drag         = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
        },
    },
})

-- Gestos do touchpad: 3 e 4 dedos trocam de workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
