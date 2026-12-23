-- Copyright (C) 2026 Sennoma-Nn
-- SPDX-License-Identifier: GPL-3.0-or-later

local bg = require("src.manager.bg")
local locale = require("src.manager.locale")
local minos = require("src.game.minos")
local push = require("lib.push")
local sfx = require("src.manager.sfx")
local skin = require("src.manager.skin")
local utils = require("src.utils.utils")
local platform = require("src.utils.platform")

local default_settings = {
    sound = {
        volume = {
            bgm = 0.4,
            sfx = 1.0,
        }
    },
    input = {
        das = 9,
        arr = 2,
        drop_arr = 2,
        preop = true,
        drop_lock = false,
        blocked_retry = true,
        keys = {
            ccw = "z",
            cw = "x",
            rot180 = "a",
            hold = "c",
            hard_drop = "space",
            soft_drop = "down",
            soft_drop_bottom = "up",
            left = "left",
            right = "right",
            menu_up = "up",
            menu_down = "down",
            menu_next = "right",
            menu_prev = "left",
            menu_reset = "backspace",
            menu_delete = "",
        }
    },
    display = {
        fullscreen = false,
        skin = "block",
        bg = "auto",
        playfield_alpha = 0.8,
        split_minos = true,
        block_connect = "eight",
        spawn_indicator = "danger",
        key_info = true,
        locale = "en",
        ez_read = true,
        block_color = {
            I4 = { 0.9, 0.3, 0.3 },
            O4 = { 0.2, 0.4, 0.9 },
            T4 = { 1.0, 0.8, 0.3 },
            S4 = { 0.2, 0.9, 0.5 },
            Z4 = { 0.3, 0.8, 0.9 },
            J4 = { 0.8, 0.8, 0.8 },
            L4 = { 0.7, 0.4, 0.9 }
        }
    },
    debug = {
        unlock = false
    },
    game = {
        fixed_step = true,
        rotation_system = "prs",
        allow_user_script = false
    }
}

Settings = utils.deep_clone(default_settings)

Settings.key_actions = { "left", "right", "ccw", "cw", "rot180", "soft_drop", "hard_drop", "soft_drop_bottom", "hold" }
Settings.menu_key_actions = { "menu_up", "menu_down", "menu_next", "menu_prev", "menu_reset", "menu_delete" }
Settings.mino_color_keys = { "I4", "O4", "T4", "S4", "Z4", "J4", "L4" }

local function make_keys_items(actions)
    local items = {}
    for i, k in ipairs(actions) do
        local key = k
        items[#items + 1] = {
            type = "keys",
            text_key = key:upper(),
            desc = "%s\r\n\n%s",
            desc_format = function(s)
                local desc_key = (key:upper()) .. "_DESC"
                local desc_text = locale.get(desc_key)
                local del = Settings.input.keys.menu_delete
                if del and del ~= "" then
                    local tip = string.format(locale.get("CLEAR_KEY_TIP"), utils.k2symbol(string.upper(del)))
                    return string.format(s, desc_text, tip)
                end
                return desc_text
            end,
            key_name = key,
            default = function() return default_settings.input.keys[key] end,
        }
    end
    return items
end

local color_channels = {
    { key = "R", index = 1 },
    { key = "G", index = 2 },
    { key = "B", index = 3 },
}

local function get_block_color(mino_key)
    local c = Settings.display.block_color[mino_key]
    return { c[1], c[2], c[3], 1 }
end

local function make_color_value_items(mino_key)
    local items = {}
    for i, j in ipairs(color_channels) do
        local ii = j.index
        items[#items + 1] = {
            type = "value",
            text_key = "COLOR_" .. j.key,
            desc_key = "COLOR_" .. j.key .. "_DESC",
            desc_format = function(desc)
                return string.format(desc, utils.to_block_symbol(mino_key:gsub("4", "")))
            end,
            min = 0,
            max = 1,
            step = 0.1,
            text_color = function()
                return get_block_color(mino_key)
            end,
            selection_color = function()
                return Colors.out_line
            end,
            selection_outline_color = function()
                return get_block_color(mino_key)
            end,
            get = function()
                return Settings.display.block_color[mino_key][ii]
            end,
            set = function(v)
                Settings.display.block_color[mino_key][ii] = v
            end,
            default = function()
                return default_settings.display.block_color[mino_key][ii]
            end,
        }
    end

    items[#items + 1] = {
        type = "action",
        text_key = "RESET",
        desc_key = "RESET_DESC",
        action = function()
            local d = default_settings.display.block_color[mino_key]
            local c = Settings.display.block_color[mino_key]
            c[1], c[2], c[3] = d[1], d[2], d[3]
        end,
    }

    return items
end

local function make_color_menu()
    local m = {}
    local entries = {}
    for i, k in ipairs(Settings.mino_color_keys) do
        local key = k
        entries[#entries + 1] = {
            type = "action",
            text = function()
                return utils.to_block_symbol(key:gsub("4", ""))
            end,
            desc_key = "MINO_COLOR_SETTING_DESC",
            desc_format = function(desc)
                return string.format(desc, utils.to_block_symbol(key:gsub("4", "")))
            end,
            jmp = "MENU_SETTINGS_COLOR_" .. key,
            text_color = function()
                return get_block_color(key)
            end,
            selection_color = function()
                return Colors.out_line
            end,
            selection_outline_color = function()
                return get_block_color(key)
            end
        }
        m["MENU_SETTINGS_COLOR_" .. key] = make_color_value_items(key)
    end
    m.MENU_SETTINGS_COLOR = entries
    return m
end

local skin_names = skin.get_list()

function Settings.rebuild_skin_menu()
    local latest = skin.get_list()
    for i = #skin_names, 1, -1 do
        skin_names[i] = nil
    end
    for i, name in ipairs(latest) do
        skin_names[i] = name
    end
end

local block_connect_values = { "eight", "four", "none" }
local block_connect_labels = { "SAME (8-WAY)", "SAME (4-WAY)", "NONE" }
local spawn_mark_values = { false, "danger", true }
local spawn_mark_labels = { "OFF", "DANGER", "ALWAYS" }

local rotation_system_values = minos.info.rs_list
local rotation_system_labels = {}
for i, name in ipairs(rotation_system_values) do
    rotation_system_labels[i] = name:upper()
end

local bg_values = { "auto" }
local bg_labels = { "AUTO" }
for i, name in ipairs(bg.get_list()) do
    bg_values[#bg_values + 1] = name
    bg_labels[#bg_labels + 1] = name:upper()
end

Settings.menu = {
    MENU_SETTINGS = {
        {
            type = "action",
            text_key = "DISPLAY",
            desc_key = "DISPLAY_DESC",
            jmp = "MENU_SETTINGS_DISPLAY",
        },
        {
            type = "action",
            text_key = "SOUND",
            desc_key = "SOUND_DESC",
            jmp = "MENU_SETTINGS_SOUND",
        },
        {
            type = "action",
            text_key = "INPUT",
            desc_key = "INPUT_DESC",
            jmp = "MENU_SETTINGS_CTRL",
        },
        {
            type = "action",
            text_key = "GAME",
            desc_key = "GAME_DESC",
            jmp = "MENU_SETTINGS_GAME",
        },
        {
            type = "action",
            text_key = "CONSOLE",
            desc_key = "CONSOLE_DESC",
            action = function()
                require("src.debug.launcher").toggle()
            end,
            display = function()
                return Settings.debug.unlock
            end
        },
    },
    MENU_SETTINGS_GAME = {
        {
            type = "toggle",
            text_key = "ALLOW_SCRIPT",
            display = function() return not platform.is_web end,
            desc = "%s\r\n\n%s",
            desc_format = function(s)
                return string.format(s, locale.get("ALLOW_SCRIPT_DESC"), locale.get("RESTART_TIP"))
            end,
            get = function() return Settings.game.allow_user_script end,
            set = function(v) Settings.game.allow_user_script = v end,
            default = function() return default_settings.game.allow_user_script end,
        },
        {
            type = "toggle",
            text_key = "FIXED_STEP",
            desc_key = "FIXED_STEP_DESC",
            get = function() return Settings.game.fixed_step end,
            set = function(v) Settings.game.fixed_step = v end,
            default = function() return default_settings.game.fixed_step end,
        },
        {
            type = "list",
            text_key = "ROTATION_SYSTEM",
            desc_key = "ROTATION_SYSTEM_DESC",
            items = rotation_system_labels,
            values = rotation_system_values,
            get_index = function()
                local current = Settings.game.rotation_system
                for i, value in ipairs(rotation_system_values) do
                    if value == current then
                        return i
                    end
                end
                return 1
            end,
            set_index = function(idx)
                Settings.game.rotation_system = rotation_system_values[idx]
            end,
            default = function() return default_settings.game.rotation_system end,
        },
    },
    MENU_SETTINGS_DISPLAY = {
        {
            type = "toggle",
            text_key = "FULLSCREEN",
            display = function() return not platform.is_web end,
            desc_key = "FULLSCREEN_DESC",
            get = function() return Settings.display.fullscreen end,
            set = function(v)
                if love.window.getFullscreen() ~= v then
                    push:switchFullscreen()
                end
                Settings.display.fullscreen = v
            end,
            default = function() return default_settings.display.fullscreen end,
        },
        {
            type = "value",
            text_key = "PLAYFIELD_ALPHA",
            desc_key = "PLAYFIELD_ALPHA_DESC",
            min = 0,
            max = 1,
            step = 0.1,
            get = function() return Settings.display.playfield_alpha end,
            set = function(v) Settings.display.playfield_alpha = v end,
            default = function() return default_settings.display.playfield_alpha end,
        },
        {
            type = "list",
            text_key = "SKIN",
            desc_key = "SKIN_DESC",
            items = skin_names,
            get_index = function()
                for i, name in ipairs(skin_names) do
                    if name == Settings.display.skin then return i end
                end
                return 1
            end,
            set_index = function(i)
                Settings.display.skin = skin_names[i]
                skin.load(Settings.display.skin)
            end,
            default = function() return default_settings.display.skin end,
        },
        {
            type = "list",
            text_key = "BACKGROUND",
            desc_key = "BACKGROUND_DESC",
            items = bg_labels,
            values = bg_values,
            get_index = function()
                local current = Settings.display.bg
                for i, value in ipairs(bg_values) do
                    if value == current then
                        return i
                    end
                end
                return 1
            end,
            set_index = function(idx)
                Settings.display.bg = bg_values[idx]
            end,
            default = function() return default_settings.display.bg end,
        },
        {
            type = "action",
            text_key = "MINO_COLOR",
            desc_key = "MINO_COLOR_DESC",
            jmp = "MENU_SETTINGS_COLOR",
        },
        {
            type = "toggle",
            text_key = "SPLIT_MINOS",
            desc_key = "SPLIT_MINOS_DESC",
            get = function() return Settings.display.split_minos end,
            set = function(v) Settings.display.split_minos = v end,
            default = function() return default_settings.display.split_minos end,
        },
        {
            type = "list",
            text_key = "BLOCK_CONNECT",
            desc_key = "BLOCK_CONNECT_DESC",
            items = block_connect_labels,
            values = block_connect_values,
            get_index = function()
                local current = Settings.display.block_connect
                for i, value in ipairs(block_connect_values) do
                    if value == current then
                        return i
                    end
                end
                return 1
            end,
            set_index = function(idx)
                Settings.display.block_connect = block_connect_values[idx]
            end,
            default = function() return default_settings.display.block_connect end,
        },
        {
            type = "list",
            text_key = "SPAWN_MARK",
            desc_key = "SPAWN_MARK_DESC",
            items = spawn_mark_labels,
            values = spawn_mark_values,
            get_index = function()
                local current = Settings.display.spawn_indicator
                for i, value in ipairs(spawn_mark_values) do
                    if value == current then
                        return i
                    end
                end
                return 2
            end,
            set_index = function(idx)
                Settings.display.spawn_indicator = spawn_mark_values[idx]
            end,
            default = function() return default_settings.display.spawn_indicator end,
        },
        {
            type = "toggle",
            text_key = "KEY_INFO",
            desc_key = "KEY_INFO_DESC",
            get = function() return Settings.display.key_info end,
            set = function(v) Settings.display.key_info = v end,
            default = function() return default_settings.display.key_info end,
        },
        {
            type = "toggle",
            text_key = "EZ_READ",
            desc_key = "EZ_READ_DESC",
            get = function() return Settings.display.ez_read end,
            set = function(v) Settings.display.ez_read = v end,
            default = function() return default_settings.display.ez_read end,
        },
        {
            type = "list",
            text_key = "LANGUAGE",
            desc_key = "LANGUAGE_DESC",
            items = locale.langs,
            get_index = function()
                for i, l in ipairs(locale.langs) do
                    if l == Settings.display.locale then return i end
                end
                return 1
            end,
            set_index = function(i)
                Settings.display.locale = locale.langs[i]
                locale.current = locale.langs[i]
            end,
            default = function() return default_settings.display.locale end,
        },
    },
    MENU_SETTINGS_SOUND = {
        {
            type = "value",
            text_key = "MUSIC_VOL",
            desc_key = "MUSIC_VOL_DESC",
            min = 0,
            max = 1,
            step = 0.1,
            get = function() return Settings.sound.volume.bgm end,
            set = function(v)
                Settings.sound.volume.bgm = v
                sfx.set_bgm_volume(v)
            end,
            default = function() return default_settings.sound.volume.bgm end,
        },
        {
            type = "value",
            text_key = "SFX_VOL",
            desc_key = "SFX_VOL_DESC",
            min = 0,
            max = 1,
            step = 0.1,
            get = function() return Settings.sound.volume.sfx end,
            set = function(v)
                Settings.sound.volume.sfx = v
                sfx.set_sfx_volume(v)
            end,
            default = function() return default_settings.sound.volume.sfx end,
        },
    },
    MENU_SETTINGS_CTRL = {
        -- 來自俄羅斯方塊中文維基的建議
        -- http://tetriswiki.cn/p/延迟自动移动

        -- 目前，这三个概念通用的中英文命名是：
        -- {| class="wikitable"
        -- ! 概念 !! 缩写 !! 英文 !! 中文 !! 问题
        -- |-
        -- | 游戏机制 || '''DAS''' || Delayed Auto Shift || '''自动移动延迟''' || 中文习惯译名改变了语序
        -- |-
        -- | 延迟时间 || '''DAS''' || Delayed Auto Shift || '''自动移动延迟''' || 短语主体是「Shift」而非「Delay」<br>而且与机制命名相同容易混淆
        -- |-
        -- | 移动间隔 || '''ARR''' || Auto Repeat Rate || '''自动重复速率''' || 「速率」的量纲应为时间的倒数<br>但现在多习惯使用时间作为单位
        -- |}
        -- 有批评观点认为，这套命名方式存在诸多问题：不仅混淆了机制与参数的名字，而且参数名字的主体、量纲都存在问题，并且两个参数的命名方式完全不对称。

        -- 对此，以 MrZ 为首的中文开发者提出了新的一套中英文命名方式：
        -- {| class="wikitable"
        -- ! 概念 !! 缩写 !! 英文 !! 中文 !! 备注
        -- |-
        -- | 游戏机制 || '''DAS''' || Delayed Auto Shift || '''延迟自动移动''' || 中文名恢复原本语序
        -- |-
        -- | 延迟时间 || '''ASD''' || Auto Shift Delay || '''自动移动延迟''' || 解决主体问题<br>并与其他延迟的命名保持一致
        -- |-
        -- | 移动间隔 || '''ASP''' || Auto Shift Period || '''自动移动周期''' || 解决量纲问题<br>并使两个参数的命名保持对称
        -- |}
        -- 不过，这套新的命名暂时还没有得到广泛使用。在本条目中，{{SITENAME}}将试用「相对更正确」的新命名。

        {
            type = "action",
            text_key = "JMP_GAME_KEYS",
            desc_key = "JMP_KEYS_DESC",
            jmp = "MENU_SETTINGS_KEYS",
        },
        {
            type = "action",
            text_key = "JMP_MENU_KEYS",
            desc_key = "JMP_KEYS_DESC",
            jmp = "MENU_SETTINGS_MENU_KEYS",
        },
        {
            type = "value",
            text_key = "DAS",
            desc_key = "DAS_DESC",
            min = 1,
            max = 20,
            get = function() return Settings.input.das end,
            set = function(v) Settings.input.das = v end,
            default = function() return default_settings.input.das end,
        },
        {
            type = "value",
            text_key = "ARR",
            desc_key = "ARR_DESC",
            min = 0,
            max = 20,
            get = function() return Settings.input.arr end,
            set = function(v) Settings.input.arr = v end,
            default = function() return default_settings.input.arr end,
        },
        {
            type = "value",
            text_key = "DP_ARR",
            desc_key = "DP_ARR_DESC",
            min = 0,
            max = 20,
            get = function() return Settings.input.drop_arr end,
            set = function(v) Settings.input.drop_arr = v end,
            default = function() return default_settings.input.drop_arr end,
        },
        {
            type = "toggle",
            text_key = "PREOP",
            desc_key = "PREOP_DESC",
            get = function() return Settings.input.preop end,
            set = function(v) Settings.input.preop = v end,
            default = function() return default_settings.input.preop end,
        },
        {
            type = "toggle",
            text_key = "DP_LOCK",
            desc_key = "DP_LOCK_DESC",
            get = function() return Settings.input.drop_lock end,
            set = function(v) Settings.input.drop_lock = v end,
            default = function() return default_settings.input.drop_lock end,
        },
        {
            type = "toggle",
            text_key = "BMR",
            desc_key = "BMR_DESC",
            get = function() return Settings.input.blocked_retry end,
            set = function(v) Settings.input.blocked_retry = v end,
            default = function() return default_settings.input.blocked_retry end,
        },
    },
    MENU_SETTINGS_KEYS = make_keys_items(Settings.key_actions),
    MENU_SETTINGS_MENU_KEYS = make_keys_items(Settings.menu_key_actions),
}

for state, items in pairs(make_color_menu()) do
    Settings.menu[state] = items
end

return Settings
