-- Copyright (C) 2026 Sennoma-Nn
-- SPDX-License-Identifier: GPL-3.0-or-later

local minos            = require("src.game.minos")
local utils            = require("src.utils.utils")
local save             = require("src.utils.save")
local game_debug       = require("src.game.debug")
local sfx              = require("src.manager.sfx")
local skin             = require("src.manager.skin")
local bg               = require("src.manager.bg")

local next_count       = 3
local bone_color       = { 1.0, 0.7, 0.0, 0.4 }

local game             = {}

game.utils             = utils
game.save              = save

game.pf_data           = {}
game.bag               = {}
game.next              = {}
game.hold              = nil
game.can_hold          = true
game.piece             = nil
game.piece_id          = 1
game.started           = false
game.pf                = nil
game.mode              = nil
game.mode_state        = nil
game.cleared           = false
game.result            = nil
game.modal_active      = false
game.modal_selection   = 1
game.mode_key          = nil
game.over              = false
game.draw_spin_mask    = false
game.active_settings   = nil
game.lock_delay_frames = 30
game.lock_resets_total = 15
game.lock_wait         = 0
game.clear_wait        = 0
game.wait              = 0
game.bone              = false
game.drop_lock_armed   = false
game.wallkick          = "prs"

game.time              = 0
game.clears            = 0
game.scores            = 0
game.level             = 1
game.ren               = -1
game.b2b               = 0
game.gravity           = 0

game.notify            = { text = nil, color = nil, time = 0 }

local cw               = { ["0"] = "R", ["R"] = "2", ["2"] = "L", ["L"] = "0" }
local ccw              = { ["0"] = "L", ["L"] = "2", ["2"] = "R", ["R"] = "0" }
local half             = { ["0"] = "2", ["2"] = "0", ["R"] = "L", ["L"] = "R" }

function game.reset()
    game.time     = -1.5
    game.clears   = 0
    game.scores   = 0
    game.level    = 1
    game.ren      = -1
    game.b2b      = 0
    game.piece_id = 1
end

function game.load_settings(override)
    game.active_settings = utils.deep_clone(Settings)
    if override then
        utils.deep_merge(game.active_settings, override)
    end
    game.wallkick = game.active_settings.game.rotation_system or "prs"
    skin.load(game.active_settings.display.skin)
end

function game.stop()
    game.reset()
    game.cleared = false
    game.result = nil
    game.started = false
    game.pf = nil
    game.piece = nil
    game.modal_active = false
    game.modal_selection = 1
    game.mode_key = nil
    game.over = false
    game.active_settings = nil
    game.lock_delay_frames = 30
    game.lock_resets_total = 15
    game.lock_wait = 0
    game.clear_wait = 0
    game.wait = 0
    game.bone = false
    game.drop_lock_armed = false
    game.wallkick = "prs"
    game.notify = { text = "Never Gonna Give You Up", color = nil, time = 0 }
    BGM = nil
    sfx.set_bgm_volume(Settings.sound.volume.bgm)
end

function game.open_modal()
    if game.cleared then return end
    game.modal_active = true
    game.modal_selection = 1
    sfx.set_bgm_volume(Settings.sound.volume.bgm / 2)
end

function game.close_modal()
    game.modal_active = false
    game.modal_selection = 1
    sfx.set_bgm_volume(Settings.sound.volume.bgm)
end

local function modal_items()
    if game.over then
        return { "RESTART", "QUIT" }
    end
    return { "CONTINUE", "RESTART", "QUIT" }
end

function game.get_modal_items()
    return modal_items()
end

function game.modal_move(delta)
    local items = modal_items()
    local n = #items
    game.modal_selection = utils.wrap_index(game.modal_selection + delta, n)
end

function game.modal_choose()
    local items = modal_items()
    local choice = items[game.modal_selection]
    if choice == "RESTART" then
        return "restart"
    elseif choice == "QUIT" then
        return "quit"
    end
    return "continue"
end

function game.set_notify(text, color)
    game.notify.text = text
    game.notify.color = color
    game.notify.time = 2
end

local function get_matrix(shape, dir)
    local m = utils.rotate_matrix(minos.data[shape].shapes, dir)
    return m, #m
end

local function piece_cells(piece)
    local m, n = get_matrix(piece.shape, piece.dir)
    local cr = 2
    local cells = {}
    for r = 1, n do
        for c = 1, n do
            if m[r][c] ~= 0 then
                cells[#cells + 1] = {
                    x = piece.x + (c - cr),
                    y = piece.y + (cr - r),
                }
            end
        end
    end
    return cells
end

local function spin_matrix(shape, dir)
    local s = minos.data[shape].spin
    local m = utils.rotate_matrix(s.mask, dir)
    return m, #m
end

local function spin_mask_cells(piece)
    local m, n = spin_matrix(piece.shape, piece.dir)
    local mm, nn = get_matrix(piece.shape, piece.dir)
    local cr = (n - nn) / 2 + 2

    local cells = {}
    for r = 1, n do
        for c = 1, n do
            local label = m[r][c]
            if label ~= 0 then
                cells[#cells + 1] = {
                    x = piece.x + (c - cr),
                    y = piece.y + (cr - r),
                    label = label,
                }
            end
        end
    end
    return cells
end

local function check_spin(piece)
    local spin_def = minos.data[piece.shape].spin
    local m, n = spin_matrix(piece.shape, piece.dir)
    local mm, nn = get_matrix(piece.shape, piece.dir)
    local cr = (n - nn) / 2 + 2

    local mask = {}
    for r = 1, n do
        for c = 1, n do
            local label = m[r][c]
            if label ~= 0 then
                local cx = piece.x + (c - cr)
                local cy = piece.y + (cr - r)
                local blocked = (cx < 1 or cx > game.pf.width or cy < 1)
                    or (game.pf_data[cy] and game.pf_data[cy][cx])
                mask[label] = (mask[label] or 0) + (blocked and 1 or 0)
            end
        end
    end

    game_debug.spin_mask(piece.shape, piece.dir, mask)

    local res = spin_def.result(mask)
    return res.spin, res.mini
end

local function collides(piece, x, y, dir)
    local m, n = get_matrix(piece.shape, dir)
    local cr = 2
    for r = 1, n do
        for c = 1, n do
            if m[r][c] ~= 0 then
                local cx = x + (c - cr)
                local cy = y + (cr - r)
                if cx < 1 or cx > game.pf.width or cy < 1 then
                    return true
                end
                local row = game.pf_data[cy]
                if row and row[cx] then
                    return true
                end
            end
        end
    end
    return false
end

local function is_grounded(piece)
    return collides(piece, piece.x, piece.y - 1, piece.dir)
end

local function drop_y(piece)
    local y = piece.y
    local d = 0
    while not collides(piece, piece.x, y - 1, piece.dir) do
        y = y - 1
        d = d + 1
    end
    return y, d
end

local function reset_lock(piece)
    game_debug.reset("old", piece)

    if piece.lock_resets > 0 then
        piece.lock_resets = piece.lock_resets - 1
        piece.lock_delay = game.lock_delay_frames / 60
    end

    game_debug.reset("new", piece)
end

local function call_hook(name)
    local mode = game.mode
    local hooks = mode and mode.hooks
    local h = hooks and hooks[name]
    if type(h) == "function" then
        h(game)
    end
end

local function clear_lines()
    local max_y = 0
    for y in pairs(game.pf_data) do
        if y > max_y then max_y = y end
    end

    local cleared = 0
    local drop = 0
    for y = 1, max_y do
        local row = game.pf_data[y]
        if row then
            local full = true
            for x = 1, game.pf.width do
                if not row[x] then
                    full = false
                    break
                end
            end
            if full then
                cleared = cleared + 1
                drop = drop + 1
                game.pf_data[y] = nil
            elseif drop > 0 then
                game.pf_data[y - drop] = row
                game.pf_data[y] = nil
                for x in pairs(row) do
                    row[x].drop_count = row[x].drop_count + 1
                end
            end
        end
    end

    if cleared > 0 then
        game.clears = game.clears + cleared
        call_hook("on_line_clear")
        bg.notify_clear(cleared)
    end

    return cleared
end

local function calc_score(cleared, is_spin, is_mini, is_perfect, b2b_eligible)
    local base
    if is_perfect then
        local pc = { [1] = 800, [2] = 1200, [3] = 1800, [4] = 2000 }
        base = pc[cleared] or 0
        if cleared == 4 and b2b_eligible then
            base = 3200
        end
    elseif is_spin then
        if cleared == 0 then
            base = is_mini and 100 or 400
        else
            local sp = { [1] = 800, [2] = 1200, [3] = 1600, [4] = 2000 }
            base = sp[cleared] or 0
        end
    else
        local ns = { [1] = 100, [2] = 300, [3] = 500, [4] = 800 }
        base = ns[cleared] or 0
    end

    local magni = type(game.level) == "number" and game.level or 0
    local total = base * magni
    if not is_perfect and b2b_eligible then
        total = total * 1.5
    end

    game_debug.score(cleared, base, game.level, total, is_spin, is_mini, is_perfect, b2b_eligible)

    return total
end

local function lock_piece(is_hard)
    game.drop_lock_armed = false
    local p = game.piece
    for _, cell in ipairs(piece_cells(p)) do
        local row = game.pf_data[cell.y]
        if not row then
            row = {}
            game.pf_data[cell.y] = row
        end
        row[cell.x] = { color = p.color, id = p.id, drop_count = 0, lock_time = game.time }
    end

    game_debug.piece("LOCK", p)
    game_debug.pf_data(game.pf, game.pf_data)

    local cleared = clear_lines()
    if cleared > 0 then
        game.ren = game.ren + 1
    else
        game.ren = -1
    end

    local is_spin = p.spin.activation
    local is_mini = is_spin and p.spin.mini

    if cleared > 0 then
        if not (cleared >= 4 or is_spin) then
            game.b2b = 0
        end
    end

    local b2b_eligible = game.b2b > 0

    if cleared > 0 then
        if cleared >= 4 or is_spin then
            game.b2b = game.b2b + 1
        end
    end

    if cleared > 0 then
        game.wait = game.clear_wait
    else
        game.wait = game.lock_wait
    end

    local is_perfect = cleared > 0 and utils.is_empty(game.pf_data)

    if is_perfect then
        sfx.play("perfect_clear")
    elseif cleared > 0 then
        sfx.play("clear")
    elseif is_hard then
        sfx.play("hard_drop")
    else
        sfx.play("lock")
    end

    game.scores = game.scores + calc_score(cleared, is_spin, is_mini, is_perfect, b2b_eligible)

    local clear_names = { "SINGLE", "DOUBLE", "TRIPLE", "QUAD" }
    if is_perfect then
        local b2b_str = b2b_eligible and "B2B & " or ""
        local prefix = is_spin and ("%s SPIN & "):format(p.shape) or ""
        game.set_notify(b2b_str .. prefix .. "PERFECT CLEAR", p.color)
    elseif is_spin then
        local mini = is_mini and "MINI " or ""
        local clear_name = (cleared > 0 and clear_names[cleared]) or "NONE"
        if cleared > 0 then
            game.set_notify(string.format("%s%s%s SPIN %s", (b2b_eligible and "B2B & " or ""), mini, p.shape, clear_name), p.color)
        end
    elseif cleared > 0 then
        game.set_notify((b2b_eligible and "B2B & " or "") .. clear_names[cleared], p.color)
    end

    if is_mini then
        game_debug.mini_spin(p)
    end

    game.piece = nil
    call_hook("on_piece_lock")
end

local function refill_bag()
    local bag = utils.shuffle({ "I", "O", "T", "S", "Z", "J", "L" })
    for _, s in ipairs(bag) do
        game.bag[#game.bag + 1] = {
            shape = s,
            color = utils.deep_clone(utils.get_value_if_func_call(minos.data[s].color)),
        }
    end
end

local function take_bag()
    if #game.bag == 0 then
        refill_bag()
    end
    return table.remove(game.bag, 1)
end

local function get_id()
    local id = game.piece_id
    game.piece_id = game.piece_id + 1
    return id
end

function game.ensure_next()
    while #game.next < next_count do
        local entry = take_bag()
        if game.bone then
            entry.color = bone_color
            entry.id = 0
        else
            entry.id = get_id()
        end
        game.next[#game.next + 1] = entry
    end
end

local function reset_piece_spin(piece)
    piece.spin.activation = false
    piece.spin.mini = false
end

local function new_piece(entry, x, y)
    return {
        id = entry.id,
        shape = entry.shape,
        dir = "0",
        x = x,
        y = y,
        color = entry.color,
        lock_delay = game.lock_delay_frames / 60,
        lock_resets = game.lock_resets_total,
        drop_sum = 0,
        spin = { activation = false, mini = false },
    }
end

local function spawn_pos(shape)
    local s = minos.data[shape].spawn or { 0, 0 }
    return math.floor(game.pf.width / 2) + s[1], game.pf.height - 1 + s[2]
end

local preinput_busy = false

local function do_preinput()
    if preinput_busy then return end
    if game.active_settings and game.active_settings.input.preop then
        preinput_busy = true
        game.input_mod.apply_preinput()
        preinput_busy = false
    end
end

function game.spawn()
    if #game.next == 0 then
        game.ensure_next()
    end
    local entry = table.remove(game.next, 1)
    local x, y = spawn_pos(entry.shape)
    game.piece = new_piece(entry, x, y)
    game.can_hold = true
    game.ensure_next()
    game_debug.piece("SPAWN", game.piece)

    do_preinput()

    if collides(game.piece, game.piece.x, game.piece.y, game.piece.dir) then
        return false
    end
    return true
end

function game.do_hold()
    if not game.piece or not game.can_hold then return end
    local old_rst = game.piece.lock_resets
    local prev_shape = game.piece.shape
    local held = game.hold
    game.hold = {
        shape = prev_shape,
        color = utils.deep_clone(game.piece.color),
        id = game.piece.id,
    }

    local entry = held or table.remove(game.next, 1)
    local x, y = spawn_pos(entry.shape)
    game.piece = new_piece(entry, x, y)
    game.piece.lock_resets = math.min(old_rst + 2, game.lock_resets_total)
    game.ensure_next()
    game.can_hold = false
    game_debug.piece("HOLD", game.piece)

    if game.active_settings and game.active_settings.input.preop then
        do_preinput()
    end
end

function game.move_left()
    local p = game.piece
    if not p then return false end
    if not collides(p, p.x - 1, p.y, p.dir) then
        if is_grounded(p) then reset_lock(p) end
        p.x = p.x - 1
        reset_piece_spin(p)
        game_debug.piece("LEFT", p)
        return true
    end
    return false
end

function game.move_right()
    local p = game.piece
    if not p then return false end
    if not collides(p, p.x + 1, p.y, p.dir) then
        if is_grounded(p) then reset_lock(p) end
        p.x = p.x + 1
        reset_piece_spin(p)
        game_debug.piece("RIGHT", p)
        return true
    end
    return false
end

local function try_wallkick(piece, nd, no_kick)
    local from = piece.dir
    local wkt = minos.data[piece.shape].wallkick and minos.data[piece.shape].wallkick[game.wallkick]
    local moves = wkt and wkt[from .. ">" .. nd]
    if not moves then return false, false end

    local limit = no_kick and 1 or #moves
    for i = 1, limit do
        local off = moves[i]
        local nx = piece.x + off[1]
        local ny = piece.y + off[2]
        if not collides(piece, nx, ny, nd) then
            piece.x, piece.y = nx, ny
            piece.dir = nd
            game_debug.wallkick(from, nd, i, off)
            local wallkicked = (off[1] ~= 0 or off[2] ~= 0)
            return true, wallkicked
        end
    end
    return false, false
end

local function rotate_to(nd, no_kick)
    local p = game.piece
    if not p or nd == p.dir then return end
    local is_grounded = is_grounded(p)
    local rotated = false
    local wallkicked = false

    local kicked, wk = try_wallkick(p, nd, no_kick)
    if kicked then
        rotated = true
        wallkicked = wk
        if is_grounded then reset_lock(p) end
    elseif not no_kick and not collides(p, p.x, p.y, nd) then
        p.dir = nd
        rotated = true
        if is_grounded then reset_lock(p) end
    end

    if rotated then
        reset_piece_spin(p)
        game_debug.piece("ROT", p)
        local is_spin, is_mini = check_spin(p)
        p.spin.activation = is_spin
        p.spin.mini = is_mini
        if is_spin then
            sfx.play("spin")
            game_debug.spin(p, is_mini)
        end
    end
end

function game.rotate_cw(no_kick)
    if game.piece then rotate_to(cw[game.piece.dir], no_kick) end
end

function game.rotate_ccw(no_kick)
    if game.piece then rotate_to(ccw[game.piece.dir], no_kick) end
end

function game.rotate_180(no_kick)
    if game.piece then rotate_to(half[game.piece.dir], no_kick) end
end

function game.soft_drop()
    local p = game.piece
    if not p then return false end
    if not collides(p, p.x, p.y - 1, p.dir) then
        p.y = p.y - 1
        reset_piece_spin(p)
        game_debug.piece("SOFT", p)
        return true
    end
    if game.active_settings and game.active_settings.input.drop_lock and game.drop_lock_armed then
        lock_piece()
    end
    return false
end

function game.hard_drop()
    local p = game.piece
    if not p then return end
    local d = 0
    p.y, d = drop_y(p)
    local _ = d > 0 and reset_piece_spin(p)
    lock_piece(true)
end

function game.soft_drop_bottom()
    local p = game.piece
    if not p then return false end
    local ny = drop_y(p)
    local d = p.y - ny
    if d > 0 then
        p.y = ny
        reset_piece_spin(p)
        game_debug.piece("SOFTBOTTOM", p)
    end
    return d > 0
end

local function apply_gravity(dt)
    local p = game.piece
    if not p then return end

    if collides(p, p.x, p.y - 1, p.dir) then
        p.drop_sum = 0
        return
    end

    p.drop_sum = p.drop_sum + game.gravity * 60 * dt
    while p.drop_sum >= 1 do
        if collides(p, p.x, p.y - 1, p.dir) then
            p.drop_sum = 0
            break
        end
        p.y = p.y - 1
        reset_piece_spin(p)
        p.drop_sum = p.drop_sum - 1
        game_debug.piece("GRAV", p)
    end
end

function game.set_result(result)
    game.result = result
end

function game.set_cleared()
    game.cleared = true
    BGM = "korobeiniki_drums"
    call_hook("on_game_end")
    call_hook("on_game_cleared")
end

function game.save_record(key, value)
    if key ~= nil and value ~= nil then
        save.update_record(key, value)
    end
end

function game.start(playfield, mode, mode_key)
    game.reset()
    game.cleared = false
    game.result = nil
    game.mode = mode
    game.mode_state = {}
    game.mode_key = mode_key
    game.pf = playfield
    game.pf_data = {}
    game.bag = {}
    game.next = {}
    game.hold = nil
    game.piece_id = 1
    game.started = true
    game.piece = nil
    game.over = false
    game.lock_delay_frames = 30
    game.lock_wait = 0
    game.clear_wait = 0
    game.wait = 0
    game.bone = false
    sfx.set_bgm_volume(Settings.sound.volume.bgm)
    game.go_played = false
    BGM = nil
    sfx.play("Ready")
    game.load_settings()
    call_hook("on_start")
end

function game.update(dt)
    if game.cleared then return end
    if game.modal_active then return end
    if game.over then return end

    game.time = game.time + dt

    if not game.go_played and game.time >= -0.5 then
        game.go_played = true
        sfx.play("Go")
    end

    local mode = game.mode
    if type(mode) == "table" then
        local info = mode.get_info
        if info then
            call_hook("update_start")

            local bgm = utils.get_value_if_func_call(info.bgm, game)
            if bgm ~= nil and game.time >= 0 then
                BGM = bgm
            end
            local bg = utils.get_value_if_func_call(info.bg, game)

            if bg ~= nil then BG = bg end

            local raw_settings = utils.get_value_if_func_call(info.settings, game)
            local settings = raw_settings and utils.resolve_deep(raw_settings, game)
            if settings then
                game.load_settings(settings)
            end

            game.lock_delay_frames = utils.get_value_if_func_call(info.lock_delay, game) or game.lock_delay_frames
            game.lock_resets_total = utils.get_value_if_func_call(info.lock_resets, game) or game.lock_resets_total
            game.lock_wait = utils.get_value_if_func_call(info.lock_wait, game) or game.lock_wait
            game.clear_wait = utils.get_value_if_func_call(info.clear_wait, game) or game.clear_wait
            game.bone = utils.get_value_if_func_call(info.bone, game) or false

            local new_level = utils.get_value_if_func_call(info.level, game) or game.level
            if type(new_level) == "number" and new_level > game.level then
                sfx.play("level_up")
            end

            game.level = new_level
            game.gravity = utils.get_value_if_func_call(info.gravity, game) or game.gravity
            game.mode_state.bgm = bgm
            game.mode_state.bg = bg
            game.mode_state.settings = settings
            game.mode_state.lock_delay = game.lock_delay_frames
            game.mode_state.lock_resets = game.lock_resets_total
            game.mode_state.lock_wait = game.lock_wait
            game.mode_state.clear_wait = game.clear_wait
            game.mode_state.bone = game.bone
            game.mode_state.level = game.level
            game.mode_state.gravity = game.gravity
            game.mode_state.goal_lines = utils.get_value_if_func_call(info.goal_lines, game)

            call_hook("update_end")
            if game.cleared then return end
        end
    end

    if game.wait > 0 then
        game.wait = game.wait - 1
        game.input_mod.update(dt)
        return
    end

    if game.notify.time > 0 then
        game.notify.time = game.notify.time - dt
        if game.notify.time < 0 then
            game.notify.time = 0
        end
    end

    game.ensure_next()

    if game.time < 0 then
        game.input_mod.update(dt)
    end

    if game.time >= 0 then
        if not game.piece then
            local is_spawn = game.spawn()
            if not is_spawn then
                game.over = true
                local mode = game.mode
                local info = mode and mode.get_info
                local save_on_over = info and utils.get_value_if_func_call(info.save_on_over, game)
                if save_on_over then
                    BGM = "korobeiniki_drums"
                else
                    sfx.set_bgm_volume(Settings.sound.volume.bgm / 2)
                end
                call_hook("on_game_end")
                call_hook("on_game_over")
                return
            end
        end

        game.input_mod.update(dt)

        apply_gravity(dt)

        if game.piece then
            if collides(game.piece, game.piece.x, game.piece.y - 1, game.piece.dir) then
                game.piece.lock_delay = game.piece.lock_delay - dt
                if game.piece.lock_delay <= 0 then
                    lock_piece()
                end
            else
                if game.piece.lock_resets > 0 then
                    game.piece.lock_delay = game.lock_delay_frames / 60
                end
            end
        end
    end
end

game.shapes = minos.data
game.bone_color = bone_color
game.get_matrix = get_matrix
game.drop_y = drop_y
game.piece_cells = piece_cells
game.spin_mask_cells = spin_mask_cells
game.spawn_point = spawn_pos

return game
