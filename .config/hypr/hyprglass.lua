-- ============================================================================
-- HyprGlass (Liquid Glass Plugin Configuration)
-- Baseado no setup Liquid Glass de saneAspect (estilo Apple / macOS Glass)
-- Efeito glass equilibrado por toda a extensão, com distorção natural e elegante
-- ============================================================================

if hl.plugin and hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass

    local glass_def = {
        -- Blur suave para clareza óptica sem criar névoa leitosa
        blur_strength        = 1.2,
        blur_iterations      = 2,

        -- Refração equilibrada por toda a janela (sem distorção exagerada)
        refraction_strength  = 2.6,
        refraction_flow      = 0.6,
        refraction_spread    = 1.0,

        -- Curvatura e relevo óptico sutil em toda a extensão
        lens_distortion      = 0.12,
        edge_thickness       = 0.08,

        -- Dispersão cromática natural e realce de bordas chanfradas
        chromatic_aberration = 0.55,
        bevel_strength       = 0.85,
        bevel_size           = 4.5,
        bevel_tint           = 0.40,
        bevel_shadow         = 0.35,
        bevel_angle          = 315.0,
        fresnel_strength     = 0.65,
        fresnel_tint         = 0.25,
        specular_strength    = 0.75,
        specular_angle       = 330.0,
        glass_opacity        = 1.0,

        dark = {
            brightness        = 1.05,
            contrast          = 1.05,
            saturation        = 1.05,
            vibrancy          = 0.25,
            vibrancy_darkness = 0.0,
            adaptive_dim      = 0.08,
            adaptive_boost    = 0.0,
            tint_color        = 0x1a1a1a18,
        },
        light = {
            brightness        = 0.95,
            contrast          = 1.0,
            saturation        = 1.0,
            vibrancy          = 0.15,
            adaptive_dim      = 0.0,
            adaptive_boost    = 0.10,
            tint_color        = 0xffffff25,
        },
    }

    hg.config({
        default_theme        = "dark",
        default_preset       = "liquid_glass",
        tint_color           = 0x1a1a1a18,

        -- Substitui o blur convencional das janelas e layers pelo shader de Liquid Glass
        manage_window_blur   = 1,
        skip_opaque_windows  = 0,

        blur_strength        = glass_def.blur_strength,
        blur_iterations      = glass_def.blur_iterations,
        refraction_strength  = glass_def.refraction_strength,
        refraction_flow      = glass_def.refraction_flow,
        refraction_spread    = glass_def.refraction_spread,
        chromatic_aberration = glass_def.chromatic_aberration,
        bevel_strength       = glass_def.bevel_strength,
        bevel_size           = glass_def.bevel_size,
        bevel_tint           = glass_def.bevel_tint,
        bevel_shadow         = glass_def.bevel_shadow,
        bevel_angle          = glass_def.bevel_angle,
        fresnel_strength     = glass_def.fresnel_strength,
        fresnel_tint         = glass_def.fresnel_tint,
        specular_strength    = glass_def.specular_strength,
        specular_angle       = glass_def.specular_angle,
        glass_opacity        = glass_def.glass_opacity,
        edge_thickness       = glass_def.edge_thickness,
        lens_distortion      = glass_def.lens_distortion,

        dark                 = glass_def.dark,
        light                = glass_def.light,

        layers               = { enabled = true },
    })

    -- Presets
    hg.preset("liquid_glass", glass_def)
    hg.preset("terminal_glass", { inherits = "liquid_glass" })

    -- Layers do sistema (Noctalia Shell e Quickshell)
    hg.layer("noctalia-bar-default", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("noctalia-panel-default", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("noctalia-dock", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("noctalia-osd", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("noctalia-launcher", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("noctalia-control-center", { preset = "liquid_glass", mask_threshold = 0.05 })
    hg.layer("quickshell", { preset = "liquid_glass", mask_threshold = 0.05 })
end
