-- Autostart
-- O Noctalia Shell gerencia barra, launcher e notificações:
-- não inicie waybar, mako, swaync nem dunst.

hl.on("hyprland.start", function()
    -- Polkit (compatível com Arch/CachyOS e Fedora/Bazzite; Noctalia também possui agente próprio)
    hl.exec_cmd("for p in /usr/lib/polkit-kde-authentication-agent-1 /usr/libexec/kf6/polkit-kde-authentication-agent-1 /usr/libexec/polkit-gnome-authentication-agent-1; do [ -x \"$p\" ] && exec \"$p\"; done")

    -- Histórico de clipboard (usado pelo Spotlight/clipboard)
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Noctalia Shell
    hl.exec_cmd("noctalia")

    -- Apps de sessão (iniciar apenas se instalado)
    hl.exec_cmd("command -v kdeconnect-indicator >/dev/null 2>&1 && kdeconnect-indicator")
end)
