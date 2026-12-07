-- ============================================================================
-- Hyprspace (Workspace Overview Plugin) Configuration
-- Docs: https://github.com/KZDKM/Hyprspace
-- ============================================================================

hl.config({
    plugin = {
        overview = {
            -- Cores e Estilo
            panelColor                  = "#14141ee6",
            panelBorderColor            = "#cba6f780",
            workspaceActiveBackground   = "#313244cc",
            workspaceInactiveBackground = "#18182580",
            workspaceActiveBorder       = "#cba6f7",
            workspaceInactiveBorder     = "#45475a40",
            panelHeight                 = 220,
            panelBorderWidth            = 2,
            workspaceMargin             = 14,
            workspaceBorderSize         = 2,
            centerAligned               = 1,
            dragAlpha                   = 0.5,

            -- Comportamento do Overview
            autoDrag                    = 1,
            autoScroll                  = 1,
            exitOnClick                 = 1,
            exitOnSwitch                = 1,
            switchOnDrop                = 0,
            showNewWorkspace            = 0,
            showEmptyWorkspace          = 0,

            -- Workspace Especial: desativado (fica FORA da listagem do Hyprspace)
            showSpecialWorkspace        = 0,

            -- Animações e Tecla de saída
            overrideAnimSpeed           = 0.0,
            exitKey                     = "Escape",
        }
    }
})
