-- ============================================================================
-- Persistência de estado (floating/tiling) e tamanho das janelas por classe
-- Usa regras dinâmicas (hl.window_rule) + fallback pós-mapeamento e salva em
-- ~/.local/state/hypr/window_states.tsv ao alternar com SUPER + A ou
-- redimensionar uma janela flutuante rastreada.
-- ============================================================================

local M = {}

local home       = os.getenv("HOME") or ""
local state_base = os.getenv("XDG_STATE_HOME")
if not state_base or state_base == "" then
    state_base = home .. "/.local/state"
end
local state_dir  = state_base .. "/hypr"
local state_file = state_dir .. "/window_states.tsv"

-- Tabela persistida: states[class_key] = { floating = boolean, w = integer, h = integer }
local states           = {}
local active_rules     = {}
local applied_addrs    = {}
local suppress_capture = {}
local last_active_addr = nil
local rule_seq         = 0

local MIN_W = 100
local MIN_H = 80

local function trim(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function escape_re2(s)
    return (s:gsub("([%.%+%-%*%?%[%]%^%$%(%)%{%}%|\\])", "\\%1"))
end

local function load_states()
    local f = io.open(state_file, "r")
    if not f then return end
    for line in f:lines() do
        local cls, flt, w, h = line:match("^([^\t]+)\t([01])\t(%d+)\t(%d+)\r?$")
        if cls and cls ~= "" then
            states[cls] = {
                floating = (flt == "1"),
                w        = tonumber(w) or 0,
                h        = tonumber(h) or 0,
            }
        end
    end
    f:close()
end

local function save_states()
    os.execute(string.format("mkdir -p %q", state_dir))
    local tmp = state_file .. ".tmp"
    local f = io.open(tmp, "w")
    if not f then return false end

    local keys = {}
    for k in pairs(states) do
        keys[#keys + 1] = k
    end
    table.sort(keys)

    for _, k in ipairs(keys) do
        local st = states[k]
        if st then
            f:write(string.format(
                "%s\t%d\t%d\t%d\n",
                k,
                st.floating and 1 or 0,
                math.floor(tonumber(st.w) or 0),
                math.floor(tonumber(st.h) or 0)
            ))
        end
    end
    f:close()
    os.remove(state_file)
    return os.rename(tmp, state_file)
end

local function get_window_by_addr(addr)
    if not addr or addr == "" then return nil end
    return hl.get_window("address:" .. tostring(addr))
end

local function get_window_key(win)
    if not win then return nil end
    if win.title == "Picture-in-Picture" then return nil end

    local raw = (win.class and win.class ~= "") and win.class or win.initial_class
    if type(raw) ~= "string" then return nil end

    local clean = trim(raw:gsub("[\t\r\n]", " "))
    if clean == "" then return nil end
    return clean
end

local function get_valid_size(win)
    if not win then return nil, nil end
    if win.fullscreen and win.fullscreen ~= 0 then return nil, nil end

    local sz = win.size
    if type(sz) ~= "table" then return nil, nil end

    local w = tonumber(sz.x or sz[1])
    local h = tonumber(sz.y or sz[2])
    if not w or not h then return nil, nil end

    w = math.floor(w + 0.5)
    h = math.floor(h + 0.5)
    if w < MIN_W or h < MIN_H then return nil, nil end
    return w, h
end

local function clamp_to_monitor(win, w, h)
    local mon = (win and win.monitor) or hl.get_active_monitor()
    if not mon then return w, h end

    local scale = tonumber(mon.scale) or 1.0
    if scale <= 0 then scale = 1.0 end

    local mw = tonumber(mon.width)
    local mh = tonumber(mon.height)
    if not mw or not mh or mw <= 0 or mh <= 0 then
        return w, h
    end

    local max_w = math.max(MIN_W, math.floor((mw / scale) - 40))
    local max_h = math.max(MIN_H, math.floor((mh / scale) - 60))

    return math.max(MIN_W, math.min(w, max_w)), math.max(MIN_H, math.min(h, max_h))
end

local function sync_rule(cls, ref_win)
    if not cls or cls == "" then return end

    if active_rules[cls] then
        pcall(function() active_rules[cls]:set_enabled(false) end)
        active_rules[cls] = nil
    end

    local entry = states[cls]
    if not entry then return end

    rule_seq = rule_seq + 1
    local match = {
        class = "^(" .. escape_re2(cls) .. ")$",
        title = "negative:^(Picture-in-Picture)$",
        modal = false,
    }

    local ok, rule
    if entry.floating then
        local spec = {
            name   = "window-state-" .. rule_seq,
            match  = match,
            float  = true,
            center = true,
        }
        if entry.w and entry.h and entry.w >= MIN_W and entry.h >= MIN_H then
            local tw, th = clamp_to_monitor(ref_win, entry.w, entry.h)
            spec.size = { tw, th }
        end
        ok, rule = pcall(hl.window_rule, spec)
    else
        ok, rule = pcall(hl.window_rule, {
            name  = "window-state-" .. rule_seq,
            match = match,
            tile  = true,
        })
    end

    if ok and rule then
        active_rules[cls] = rule
    end
end

local function suppress_temporarily(addr, ms)
    if not addr or addr == "" then return end
    local key = tostring(addr)
    suppress_capture[key] = true
    hl.timer(function()
        suppress_capture[key] = nil
    end, { timeout = ms, type = "oneshot" })
end

local function center_if_active(addr)
    if not addr or addr == "" then return end
    local active = hl.get_active_window()
    if active and tostring(active.address) == tostring(addr) then
        pcall(hl.dispatch, hl.dsp.window.center())
    end
end

local function apply_floating_size(win, w, h)
    if not win or not win.address then return end
    local addr   = tostring(win.address)
    local target = "address:" .. addr
    local tw, th = clamp_to_monitor(win, w, h)

    pcall(hl.dispatch, hl.dsp.window.resize({ x = tw, y = th, relative = false, window = target }))
    center_if_active(addr)
end

local function capture_window_size(win, persist)
    if not win or not win.address then return false end
    local addr = tostring(win.address)
    if suppress_capture[addr] then return false end
    if not win.floating then return false end

    local key = get_window_key(win)
    if not key then return false end

    local entry = states[key]
    if not entry or not entry.floating then return false end

    local w, h = get_valid_size(win)
    if not w or not h then return false end

    if entry.w == w and entry.h == h then return false end

    entry.w = w
    entry.h = h
    sync_rule(key, win)
    if persist then
        save_states()
    end
    return true
end

function M.toggle_float()
    local win = hl.get_active_window()
    if not win then return end

    local key = get_window_key(win)
    if not key then
        pcall(hl.dispatch, hl.dsp.window.float({ action = "toggle" }))
        return
    end

    local addr   = tostring(win.address or "")
    local target = addr ~= "" and ("address:" .. addr) or nil
    local prev   = states[key] or {}

    if win.floating then
        -- Indo de flutuante -> tiling: preserva o último tamanho flutuante válido
        local cw, ch = get_valid_size(win)
        states[key] = {
            floating = false,
            w        = cw or prev.w or 0,
            h        = ch or prev.h or 0,
        }
        sync_rule(key, win)
        save_states()

        suppress_temporarily(addr, 250)
        pcall(hl.dispatch, hl.dsp.window.float({ action = "toggle", window = target }))
    else
        -- Indo de tiling -> flutuante
        suppress_temporarily(addr, 350)
        pcall(hl.dispatch, hl.dsp.window.float({ action = "toggle", window = target }))

        if prev.w and prev.h and prev.w >= MIN_W and prev.h >= MIN_H then
            local cur = (addr ~= "" and get_window_by_addr(addr)) or win
            local tw, th = clamp_to_monitor(cur, prev.w, prev.h)
            states[key] = {
                floating = true,
                w        = tw,
                h        = th,
            }
            sync_rule(key, cur)
            save_states()

            if addr ~= "" then
                apply_floating_size(cur, tw, th)
                hl.timer(function()
                    local w_now = get_window_by_addr(addr)
                    if w_now and w_now.floating then
                        local nw, nh = get_valid_size(w_now)
                        if not nw or not nh or math.abs(nw - tw) > 4 or math.abs(nh - th) > 4 then
                            apply_floating_size(w_now, tw, th)
                        end
                    end
                end, { timeout = 80, type = "oneshot" })
            end
        else
            local cur = (addr ~= "" and get_window_by_addr(addr)) or win
            local cw, ch = get_valid_size(cur)
            states[key] = {
                floating = true,
                w        = cw or 0,
                h        = ch or 0,
            }
            sync_rule(key, cur)
            save_states()

            if addr ~= "" then
                hl.timer(function()
                    local w_now = get_window_by_addr(addr)
                    if w_now and w_now.floating then
                        local nw, nh = get_valid_size(w_now)
                        if nw and nh then
                            states[key] = {
                                floating = true,
                                w        = nw,
                                h        = nh,
                            }
                            sync_rule(key, w_now)
                            save_states()
                        end
                    end
                end, { timeout = 80, type = "oneshot" })
            end
        end
    end
end

local function ensure_state_post_map(addr, attempt)
    local cur = get_window_by_addr(addr)
    if not cur then return end

    local key = get_window_key(cur)
    if not key or not cur.mapped then
        if attempt < 2 then
            hl.timer(function()
                ensure_state_post_map(addr, attempt + 1)
            end, { timeout = 120, type = "oneshot" })
        end
        return
    end

    applied_addrs[addr] = true

    local entry = states[key]
    if not entry then return end

    local target = "address:" .. addr
    suppress_temporarily(addr, 350)

    if entry.floating then
        if not cur.floating then
            pcall(hl.dispatch, hl.dsp.window.float({ action = "toggle", window = target }))
            cur = get_window_by_addr(addr) or cur
        end
        if cur.floating and entry.w and entry.h and entry.w >= MIN_W and entry.h >= MIN_H then
            local tw, th = clamp_to_monitor(cur, entry.w, entry.h)
            local nw, nh = get_valid_size(cur)
            if not nw or not nh or math.abs(nw - tw) > 8 or math.abs(nh - th) > 8 then
                apply_floating_size(cur, tw, th)
            end
        end
    else
        if cur.floating then
            pcall(hl.dispatch, hl.dsp.window.float({ action = "toggle", window = target }))
        end
    end
end

local function schedule_post_map(win)
    if not win or not win.address then return end
    local addr = tostring(win.address)
    if applied_addrs[addr] then return end

    local key = get_window_key(win)
    if key and not states[key] then
        applied_addrs[addr] = true
        return
    end

    hl.timer(function()
        ensure_state_post_map(addr, 1)
    end, { timeout = 50, type = "oneshot" })
end

load_states()
for cls in pairs(states) do
    sync_rule(cls)
end

hl.on("window.open_early", function()
    if last_active_addr then
        local prev_win = get_window_by_addr(last_active_addr)
        if prev_win then
            capture_window_size(prev_win, true)
        end
    end
end)

hl.on("window.open", schedule_post_map)
hl.on("window.class", schedule_post_map)

hl.on("window.active", function(win)
    if last_active_addr then
        local prev_win = get_window_by_addr(last_active_addr)
        if prev_win then
            capture_window_size(prev_win, true)
        end
    end
    last_active_addr = (win and win.address) and tostring(win.address) or nil
end)

hl.on("window.update_state", function(win)
    if win then
        capture_window_size(win, true)
    end
end)

hl.on("window.close", function(win)
    if not win or not win.address then return end
    capture_window_size(win, true)
    local addr = tostring(win.address)
    applied_addrs[addr]    = nil
    suppress_capture[addr] = nil
    if last_active_addr == addr then
        last_active_addr = nil
    end
end)

local function persist_all_open()
    local changed = false
    local wins = hl.get_windows() or {}
    for _, w in ipairs(wins) do
        if capture_window_size(w, false) then
            changed = true
        end
    end
    if changed then
        save_states()
    end
end

hl.on("config.unload", persist_all_open)
hl.on("hyprland.shutdown", persist_all_open)

M.sync_rule    = sync_rule
M.save_states  = save_states
M.active_rules = active_rules
M.states       = states
M.state_file   = state_file

return M
