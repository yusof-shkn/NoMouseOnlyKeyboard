-- Virtual desktops (like Windows' Win+Ctrl+Left/Right), added 2026-12-07.
--
-- Each desktop has its own workspaces 1..10, mapped onto Hyprland workspace ids:
--   desktop 1 = ids  1..10   (the workspaces you always had)
--   desktop 2 = ids 11..20
--   desktop 3 = ids 21..30   ... up to desktop 9 = ids 81..90
-- The current desktop is worked out from the active workspace id, so there is
-- no state to lose on a config reload. A desktop "exists" once it has a window.
--
-- Global (Desktops) so it can be tested from a shell:
--   hyprctl eval 'Desktops.go(2)'
-- Bar: ~/.config/hypr/scripts/waybar-workspaces.py shows only the current
-- desktop's workspaces, plus "D1 D2 ..." once more than one desktop is in use.

local M = {}

M.PER_DESKTOP = 10
M.MAX = 9

-- Workspace index (1..10) last seen on each desktop, so going back to a
-- desktop lands where you left it. Reset by a config reload (harmless).
M.last = M.last or {}

local function split(id)
    if not id or id < 1 or id > M.PER_DESKTOP * M.MAX then return 1, 1 end
    return (id - 1) // M.PER_DESKTOP + 1, (id - 1) % M.PER_DESKTOP + 1
end

local function ws_id(desk, idx) return (desk - 1) * M.PER_DESKTOP + idx end

-- Current desktop and workspace index on the focused monitor.
function M.current()
    local ws = hl.get_active_workspace()
    return split(ws and ws.id)
end

-- Workspace indexes (sorted) on a desktop that exist and hold windows.
local function occupied(desk)
    local out = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        local id = ws.id
        if id and id >= 1 and not ws.special and ws.windows > 0 then
            local d, i = split(id)
            if d == desk then out[#out + 1] = i end
        end
    end
    table.sort(out)
    return out
end

local function focus_id(id)
    hl.dispatch(hl.dsp.focus({ workspace = tostring(id) }))
end

-- SUPER+1..0: workspace N of the current desktop.
function M.focus(idx)
    local d = M.current()
    focus_id(ws_id(d, idx))
end

-- SUPER+SHIFT+1..0: move the active window to workspace N of this desktop.
function M.move(idx)
    local d = M.current()
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(ws_id(d, idx)) }))
end

-- Absolute workspace id for index N on the current desktop (for scripts).
function M.id(idx)
    local d = M.current()
    return ws_id(d, idx)
end

-- ALT+U / ALT+O: previous / next workspace, staying inside this desktop.
function M.step(delta, move_window)
    local d, i = M.current()
    local n = math.max(1, math.min(M.PER_DESKTOP, i + delta))
    if n == i then return end
    if move_window then
        hl.dispatch(hl.dsp.window.move({ workspace = tostring(ws_id(d, n)) }))
    else
        focus_id(ws_id(d, n))
    end
end

-- SUPER+scroll, SUPER+SHIFT+Tab: previous / next workspace that has windows,
-- wrapping around, inside this desktop.
function M.cycle(delta)
    local d, i = M.current()
    local list = occupied(d)
    if #list == 0 then return end
    local target
    if delta > 0 then
        for _, v in ipairs(list) do if v > i then target = v break end end
        target = target or list[1]
    else
        for k = #list, 1, -1 do if list[k] < i then target = list[k] break end end
        target = target or list[#list]
    end
    if target ~= i then focus_id(ws_id(d, target)) end
end

-- SUPER+CTRL+Down: first workspace on this desktop with no windows.
function M.empty()
    local d = M.current()
    local used = {}
    for _, v in ipairs(occupied(d)) do used[v] = true end
    for idx = 1, M.PER_DESKTOP do
        if not used[idx] then focus_id(ws_id(d, idx)) return end
    end
end

-- SUPER+CTRL+1..9: switch to desktop N, on the workspace you last used there
-- (or its first workspace with windows, or workspace 1).
function M.go(desk)
    if desk < 1 or desk > M.MAX then return end
    local d, i = M.current()
    if desk == d then return end
    M.last[d] = i
    local idx = M.last[desk] or occupied(desk)[1] or 1
    focus_id(ws_id(desk, idx))
end

-- SUPER+U / SUPER+O: previous / next desktop (stops at 1 and 9).
function M.shift(delta)
    local d = M.current()
    M.go(d + delta)
end

-- SUPER+CTRL+SHIFT+1..9: send the active window to desktop N, same workspace
-- number, and stay here.
function M.send(desk)
    if desk < 1 or desk > M.MAX then return end
    local d, i = M.current()
    if desk == d then return end
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(ws_id(desk, i)), follow = false }))
end

Desktops = M
return M
