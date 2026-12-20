-- Rex config migrated from tmux
-- https://www.superlogical.com/rex/docs/customize/config

-- Prefix ctrl+q: pressing it twice sends ctrl+q to the program.
rex.bind("ctrl+q>ctrl+q", "pane.send_key", { key = "ctrl+q" })

-------- Keybind settings

rex.bind("ctrl+q>shift+r", "client.config.reload")

---- Keybind: Navigations

rex.bind("ctrl+q>shift+9", "session.previous")
rex.bind("ctrl+q>shift+0", "session.next")
rex.bind("ctrl+q>shift+t", "session.switch")
rex.bind("ctrl+q>shift+s", "my_new_session")

-- Pick a ghq-managed repository with fzf and switch to the session named after
-- its basename, creating the session in that directory if needed.
local ghq_session_sh = [[
    dir=$(ghq list -p | fzf) || exit 0
    name=$(basename "$dir")
    sid=$(rex session ls --json | jq -r --arg n "$name" '[.sessions[] | select(.label == $n)][0].session_id // empty')
    [ -n "$sid" ] || sid=$(rex new "$name" --cwd "$dir" --json | jq -r .session_id)
    rex do session.select session_id="$sid"
]]
rex.bind("ctrl+q>shift+g", "my_popup", {
    command = { "/bin/zsh", "-ic", ghq_session_sh },
    size = 0.9,
})

rex.bind("ctrl+q>p", "my_cycle_tab", { direction = "prev" })
rex.bind("ctrl+q>n", "my_cycle_tab", { direction = "next" })
rex.bind("ctrl+q>ctrl+p", "my_cycle_tab", { direction = "prev" })
rex.bind("ctrl+q>ctrl+n", "my_cycle_tab", { direction = "next" })
rex.bind("ctrl+q>o", "client.tab.new")
rex.bind("ctrl+q>ctrl+o", "client.tab.new")
rex.bind("ctrl+q>shift+,", "client.tab.move.backward")
rex.bind("ctrl+q>shift+.", "client.tab.move.forward")

rex.bind("ctrl+q>0", "client.tab.goto", { index = 1 })
rex.bind("ctrl+q>1", "client.tab.goto", { index = 2 })
rex.bind("ctrl+q>2", "client.tab.goto", { index = 3 })
rex.bind("ctrl+q>3", "client.tab.goto", { index = 4 })
rex.bind("ctrl+q>4", "client.tab.goto", { index = 5 })
rex.bind("ctrl+q>5", "client.tab.goto", { index = 6 })

rex.bind("ctrl+q>'", "my_last", { scope = "window" })
rex.bind("ctrl+q>ctrl+'", "my_last", { scope = "window" })
rex.bind("ctrl+q>,", "my_last", { scope = "session" })
rex.bind("ctrl+q>ctrl+,", "my_last", { scope = "session" })

rex.bind("ctrl+q>h", "my_focus", { direction = "left" })
rex.bind("ctrl+q>j", "my_focus", { direction = "down" })
rex.bind("ctrl+q>k", "my_focus", { direction = "up" })
rex.bind("ctrl+q>l", "my_focus", { direction = "right" })
rex.bind("ctrl+q>ctrl+h", "my_focus", { direction = "left" })
rex.bind("ctrl+q>ctrl+j", "my_focus", { direction = "down" })
rex.bind("ctrl+q>ctrl+k", "my_focus", { direction = "up" })
rex.bind("ctrl+q>ctrl+l", "my_focus", { direction = "right" })
rex.bind("ctrl+q>shift+h", "my_focus", { direction = "left", zoom = true })
rex.bind("ctrl+q>shift+j", "my_focus", { direction = "down", zoom = true })
rex.bind("ctrl+q>shift+k", "my_focus", { direction = "up", zoom = true })
rex.bind("ctrl+q>shift+l", "my_focus", { direction = "right", zoom = true })

rex.bind("ctrl+q>enter", "pane.zoom")
rex.bind("ctrl+q>ctrl+enter", "pane.zoom")

rex.bind("ctrl+q>shift+c", "pane.close_others")
rex.bind("ctrl+q>shift+[", "my_swap_pane", { direction = "prev" })
rex.bind("ctrl+q>shift+]", "my_swap_pane", { direction = "next" })

rex.bind("ctrl+q>i", "pane.split", { direction = "right" })
rex.bind("ctrl+q>u", "pane.split", { direction = "down" })
rex.bind("ctrl+q>v", "my_split_with_ratio", { direction = "down", percent = 30 })
rex.bind("ctrl+q>shift+v", "my_split_with_ratio", { direction = "right", percent = 36 })

---- Keybind: Resizing

rex.mode("eq", { exclusive = true })
rex.bind("ctrl+q>=", "client.mode.enter", { name = "eq", once = true })
rex.bind("eq/ctrl+[", "client.mode.exit")
rex.bind("eq/w", "my_resize_to", { axis = "width", percent = 50 })
rex.bind("eq/h", "my_resize_to", { axis = "height", percent = 50 })

rex.mode("resize", { exclusive = true })
rex.bind("resize/ctrl+[", "client.mode.exit")
rex.bind("ctrl+q>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { amount = 3, direction = "left" })
rex.bind("resize/j", "pane.resize", { amount = 1, direction = "down" })
rex.bind("resize/k", "pane.resize", { amount = 1, direction = "up" })
rex.bind("resize/l", "pane.resize", { amount = 3, direction = "right" })
rex.bind("resize/v", "my_resize_to", { axis = "height", percent = 36 })
rex.bind("resize/shift+v", "my_resize_to", { axis = "width", percent = 30 })

---- Keybind: Copy mode

rex.bind("ctrl+q>[", "pane.copy_mode.enter")
rex.bind("copy/ctrl+[", "pane.copy_mode.exit")
rex.bind("copy/shift+k", "pane.copy_mode.move", { to = "scroll_up", count = 2 })
rex.bind("copy/shift+j", "pane.copy_mode.move", { to = "scroll_down", count = 2 })
rex.bind("copy/ctrl+k", "client.prompt.previous")
rex.bind("copy/ctrl+j", "client.prompt.next")

---- Keybind: Others

-- Override some default key bindings related to Enter and let them just emits Enter.
-- By pressing Enter immediately after some keys using Ctrl or Super,
-- I sometimes accidentally input these bindings but I always just want to input Enter.
rex.bind("ctrl+enter", "pane.send_key", { key = "enter" })
rex.bind("cmd+enter", "pane.send_key", { key = "enter" })

rex.bind("ctrl+q>e", "my_popup")

-------- Custom actions

local function window_of_block(view, block_id)
    local function has(node)
        if type(node) ~= "table" then return false end
        if node.block_id == block_id then return true end
        for _, v in pairs(node) do
            if has(v) then return true end
        end
        return false
    end
    for i, win in ipairs(view.windows or {}) do
        if has(win.layers) then return i, win end
    end
end

---- Move focus like tmux: remember the last pane (block)

-- When several panes border the current one in that
-- direction, go to the one that was focused most recently.
local focus_seen = {}  -- block_id -> sequence number of its last visit
local focus_seq = 0

local function touch_focus(block_id)
    focus_seq = focus_seq + 1
    focus_seen[block_id] = focus_seq
end

-- Compare floating-point numbers, treating differences below TOLERANCE
-- (e.g. rounding errors from addition) as equal.
local TOLERANCE = 1e-6
local function approx_eq(a, b)
    return math.abs(a - b) < TOLERANCE
end

-- Collect { id, x, y, w, h } for every tiled pane of the window holding block_id.
local function panes_around(view, block_id)
    local function leaves(node, out)
        if type(node) ~= "table" then return out end
        if node.block_id and node.rect then
            local r = node.rect
            out[#out + 1] = { id = node.block_id, x = r[1], y = r[2], w = r[3], h = r[4] }
        end
        if node.split then
            leaves(node.split.before, out)
            leaves(node.split.after, out)
        end
        return out
    end
    for _, win in ipairs(view.windows or {}) do
        for _, layer in ipairs(win.layers or {}) do
            if layer.kind == "tiled" then
                local ps = leaves(layer.layout, {})
                for _, p in ipairs(ps) do
                    if p.id == block_id then return ps, p end
                end
            end
        end
    end
end

-- How much two panes overlap horizontally or vertically.
local function overlap_x(a, b)
    return math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x)
end
local function overlap_y(a, b)
    return math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y)
end

-- For each direction, whether pane p touches the edge of pane cur on that
-- side, and how much they overlap along the other axis.
local neighbor_tests = {
    left  = function(p, cur) return approx_eq(p.x + p.w, cur.x), overlap_y(p, cur) end,
    right = function(p, cur) return approx_eq(cur.x + cur.w, p.x), overlap_y(p, cur) end,
    up    = function(p, cur) return approx_eq(p.y + p.h, cur.y), overlap_x(p, cur) end,
    down  = function(p, cur) return approx_eq(cur.y + cur.h, p.y), overlap_x(p, cur) end,
}

rex.action{
    name = "my_focus",
    title = "Focus Pane (remember last)",
    -- With zoom, also zoom the destination pane like tmux's
    -- `select-pane -L \; resize-pane -Z`.
    args = {
        type = "object",
        properties = {
            direction = {
                type = "string",
                enum = { "left", "down", "up", "right" },
            },
            zoom = { type = "boolean" },
        },
        required = { "direction" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local dir = args.direction
        local view, err = rex.session.view{}
        if err ~= nil then error(err, 0) end
        local panes, cur = panes_around(view, ctx.block_id)
        if not cur then
            -- Not in a tiled layer (e.g. floating): leave it to the client.
            rex.client.queue("pane.focus", { direction = dir })
            return
        end

        -- Candidates touch the current pane's edge on that side and overlap it
        -- along the other axis. overlap is used to break ties.
        local best, best_seen, best_overlap
        for _, p in ipairs(panes) do
            local touches, overlap = neighbor_tests[dir](p, cur)
            if touches and overlap > TOLERANCE then
                local seen = focus_seen[p.id] or 0
                if not best or seen > best_seen
                    or (seen == best_seen and overlap > best_overlap) then
                    best, best_seen, best_overlap = p, seen, overlap
                end
            end
        end

        if not best then
            if args.zoom then
                -- Nothing on that side: just zoom the current pane.
                local _, zerr = rex.session.zoom_block{ block_id = cur.id, zoom = true }
                if zerr ~= nil then error(zerr, 0) end
            else
                -- Nothing on that side: keep the client's own behavior.
                rex.client.queue("pane.focus", { direction = dir })
            end
            return
        end

        touch_focus(cur.id)
        touch_focus(best.id)
        local ferr
        if args.zoom then
            -- zoom_block also moves focus to the block.
            _, ferr = rex.session.zoom_block{ block_id = best.id, zoom = true }
        else
            _, ferr = rex.session.focus_block{ block_id = best.id }
        end
        if ferr ~= nil then error(ferr, 0) end
    end,
}

---- Split with custom ratio

rex.action{
    name = "my_split_with_ratio",
    title = "Split Pane by Percent",
    args = {
        type = "object",
        properties = {
            direction = {
                type = "string",
                enum = { "left", "down", "up", "right" },
            },
            percent = {
                type = "number",
                exclusiveMinimum = 0,
                exclusiveMaximum = 100,
            },
        },
        required = { "direction" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local dir = args.direction
        local pct = args.percent or 50

        -- new_split's ratio is the share of the BEFORE part (left/top),
        -- so convert "new pane gets pct%" depending on which side it goes.
        local before = (dir == "left" or dir == "up")

        -- Start in the directory of the focused pane's foreground process.
        local proc = rex.block.call("com.superlogical.terminal", "process", {})
        local cwd = proc and proc.foreground and proc.foreground.cwd

        local _, err = rex.session.new_split{
            anchor_id = ctx.block_id,
            direction = (dir == "left" or dir == "right") and "horizontal" or "vertical",
            side      = before and "before" or "after",
            -- Note that the ratio is ignored if the following setting is on:
            -- `Interface > Customize Panes > Autobalance splits`
            ratio     = before and pct / 100 or 1 - pct / 100,
            focus     = true,
            layout    = rex.layout.block{
                flavor  = "com.superlogical.terminal.shell",
                options = { cwd = cwd },
            },
        }
        if err ~= nil then error(err, 0) end
    end,
}

---- Display a popup

-- Like tmux's `display-popup -E`: open a centered floating pane. With command,
-- the pane closes when the command exits; without it, a shell opens.
rex.action{
    name = "my_popup",
    title = "Popup",
    args = { command = "array?", size = "number?" },
    run = function(ctx, args)
        local sz = args.size or 0.8
        local proc = rex.block.call("com.superlogical.terminal", "process", {})
        local cwd = proc and proc.foreground and proc.foreground.cwd
        local _, err = rex.session.new_layer{
            bounds = { (1 - sz) / 2, (1 - sz) / 2, sz, sz },  -- centered
            focus = true,
            layout = rex.layout.block{
                flavor = "com.superlogical.terminal.shell",
                options = { cwd = cwd, command = args.command },
            },
        }
        if err ~= nil then error(err, 0) end
    end,
}

---- Jump to the last window (tab) and session

-- Like tmux's last-window / switch-client -l: go back to the most recently
-- focused place outside the current window or session.
rex.action{
    name = "my_last",
    title = "Last Window / Session",
    args = {
        type = "object",
        properties = {
            scope = {
                type = "string",
                enum = { "window", "session" },
            },
        },
        required = { "scope" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local view, verr = rex.session.view{}
        if verr ~= nil then error(verr, 0) end
        local _, win = window_of_block(view, ctx.block_id)
        local cur_win = win and win.window_id or view.active_window_id

        local q
        if args.scope == "session" then
            q = { not_session_id = ctx.session_id }
        else
            q = { session_id = ctx.session_id, not_window_id = cur_win }
        end
        local r, err = rex.call("focus_history.reverse", q)
        if err ~= nil then error(err, 0) end
        -- Moving the server's focus doesn't change what the app shows, so ask
        -- the app to show the place we went back to.
        if r and r.reversed then
            rex.client.queue("session.select", {
                session_id = r.session_id,
                window_id  = r.window_id,
            })
        end
    end,
}

---- Cycle tabs within the current session

-- Like client.tab.next / previous, but wraps around within the current session.
-- Those move into other sessions when tabs are shown on the side.
rex.action{
    name = "my_cycle_tab",
    title = "Show Previous / Next Tab in Session",
    args = {
        type = "object",
        properties = {
            direction = { type = "string", enum = { "prev", "next" } },
        },
        required = { "direction" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local view, err = rex.session.view{}
        if err ~= nil then error(err, 0) end
        local i = window_of_block(view, ctx.block_id)
        if not i then return end

        local wins = view.windows
        local step = args.direction == "prev" and -1 or 1
        local target = wins[(i - 1 + step) % #wins + 1]
        rex.client.queue("session.select", {
            session_id = ctx.session_id,
            window_id  = target.window_id,
        })
    end,
}

---- Swap panes like tmux's swap-pane -U / -D

-- Swap the current pane with the previous or next one in the window's layout
-- order, wrapping around. The current pane keeps focus and moves with it.
rex.action{
    name = "my_swap_pane",
    title = "Swap Pane with Previous / Next",
    args = {
        type = "object",
        properties = {
            direction = { type = "string", enum = { "prev", "next" } },
        },
        required = { "direction" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local view, err = rex.session.view{}
        if err ~= nil then error(err, 0) end
        local panes, cur = panes_around(view, ctx.block_id)
        if not cur or #panes < 2 then return end

        local i
        for k, p in ipairs(panes) do
            if p.id == cur.id then i = k end
        end
        local step = args.direction == "prev" and -1 or 1
        local other = panes[(i - 1 + step) % #panes + 1]

        local _, serr = rex.session.swap_blocks{ block_id = cur.id, other_block_id = other.id }
        if serr ~= nil then error(serr, 0) end
    end,
}

---- Create sessions

-- Create a session whose first terminal starts in cwd, and show it in the app.
local function open_new_session(label, cwd)
    local r, err = rex.call("session.create", {
        label = label,
        initial_windows = {
            {
                layout = rex.layout.block{
                    flavor = "com.superlogical.terminal.shell",
                    options = { cwd = cwd },
                },
            },
        },
    })
    if err ~= nil then error(err, 0) end
    rex.client.queue("session.select", { session_id = r.session_id })
end

-- Like tmux's `command-prompt -I "new-session -s "`: ask for a name and create
-- a session there, starting in the current pane's directory.
rex.action{
    name = "my_new_session",
    title = "New Named Session…",
    run = function(ctx, args)
        local name = rex.ui.input{
            title = "New session",
            placeholder = "Session name",
            confirm = "Create session",
        }
        if name == nil or name == "" then return end

        local proc = rex.block.call("com.superlogical.terminal", "process", {})
        local cwd = proc and proc.foreground and proc.foreground.cwd
        open_new_session(name, cwd)
    end,
}

---- Resize a pane like tmux's resize-pane -x / -y N%

-- Find the innermost split of the given direction that contains block_id.
-- Returns that layout node and the side ("before" / "after") the block is on.
local function enclosing_split(node, block_id, direction)
    local function walk(n)
        if type(n) ~= "table" then return false end
        if n.block_id == block_id then return true end
        if not n.split then return false end
        for _, side in ipairs({ "before", "after" }) do
            local found, hit = walk(n.split[side])
            if found then
                if hit then return true, hit end
                if n.split.direction == direction then
                    return true, { node = n, side = side }
                end
                return true
            end
        end
        return false
    end
    local _, hit = walk(node)
    if hit then return hit.node, hit.side end
end

local function first_block(node)
    if node.block_id then return node.block_id end
    return first_block(node.split.before)
end

-- Make the current pane percent% of the window's width or height by moving
-- the border of the innermost split along that axis.
rex.action{
    name = "my_resize_to",
    title = "Resize Pane to Percent of Window",
    args = {
        type = "object",
        properties = {
            axis = {
                type = "string",
                enum = { "width", "height" },
            },
            percent = {
                type = "number",
                exclusiveMinimum = 0,
                exclusiveMaximum = 100,
            },
        },
        required = { "axis", "percent" },
        additionalProperties = false,
    },
    run = function(ctx, args)
        local direction = args.axis == "width" and "horizontal" or "vertical"
        local view, err = rex.session.view{}
        if err ~= nil then error(err, 0) end

        local node, side
        for _, win in ipairs(view.windows or {}) do
            for _, layer in ipairs(win.layers or {}) do
                if layer.kind == "tiled" and not node then
                    node, side = enclosing_split(layer.layout, ctx.block_id, direction)
                end
            end
        end
        -- The pane already spans the whole axis: nothing to resize.
        if not node then return end

        -- rect is [x, y, w, h] as fractions of the window.
        local extent = direction == "horizontal" and node.rect[3] or node.rect[4]
        local share = math.min(math.max(args.percent / 100 / extent, 0.01), 0.99)
        local _, rerr = rex.session.resize_pane{
            before_block_id = first_block(node.split.before),
            after_block_id = first_block(node.split.after),
            direction = direction,
            ratio = side == "before" and share or 1 - share,
        }
        if rerr ~= nil then error(rerr, 0) end
    end,
}
