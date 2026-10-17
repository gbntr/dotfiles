-- Autostart
-- O MacShell substitui barra e notificações (ele é dono de org.freedesktop.Notifications):
-- não inicie waybar, mako, swaync nem dunst.

hl.on("hyprland.start", function()
    -- Polkit
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

    -- Histórico de clipboard (usado pelo Spotlight/clipboard do MacShell)
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- MacShell: relança sozinho se cair (ver "Known issues" no README do MacShell)
    hl.exec_cmd("sh ~/.config/hypr/scripts/start_macshell.sh")

    -- Apps de sessão
    hl.exec_cmd("kdeconnect-indicator")
end)
