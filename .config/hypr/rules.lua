-- Regras de janela e de layer

-- Ignora pedidos de maximizar vindos dos apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Corrige arrastes fantasma do XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Utilitários flutuantes
hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor)$" },
    float  = true,
    center = true,
})

-- Picture-in-Picture
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
})

-- Todas as janelas ficam estritamente sólidas (1.0), sem blur e sem Liquid Glass por padrão
hl.window_rule({
    name    = "default-solid",
    match   = { class = ".*" },
    opacity = "1.0 override 1.0 override",
    opaque  = true,
    no_blur = true,
    tag     = "+hyprglass_disabled",
})

-- Apenas Nautilus e Kitty mantêm fundo translúcido com texto 100% opaco e Liquid Glass
local glass_apps = {
    { name = "nautilus", class = "^(org\\.gnome\\.Nautilus)$" },
    { name = "kitty",    class = "^(kitty)$" },
}

for _, app in ipairs(glass_apps) do
    hl.window_rule({
        name    = app.name .. "-glass-untag",
        match   = { class = app.class },
        tag     = "-hyprglass_disabled",
    })
    hl.window_rule({
        name    = app.name .. "-glass",
        match   = { class = app.class },
        opacity = "1.0 override 1.0 override",
        opaque  = false,
        no_blur = false,
        tag     = "+hyprglass_enabled",
    })
end

-- Janela de Configurações do Noctalia
hl.window_rule({
    name   = "noctalia-settings",
    match  = { class = "^(dev\\.noctalia\\.Noctalia|Noctalia)$" },
    float  = true,
    center = true,
    size   = { 1080, 920 },
})

-- Superfícies do Noctalia Shell: blur e sem animações conflitantes
hl.layer_rule({ name = "noctalia-blur", match = { namespace = "^(noctalia-(bar|panel|osd|dock).*|quickshell.*)$" }, blur = true, ignore_alpha = 0.2, no_anim = true })
