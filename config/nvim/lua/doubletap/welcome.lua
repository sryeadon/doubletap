local M = {}

local api = vim.api
local theme = require("doubletap.theme")

local ns = api.nvim_create_namespace("doubletap.welcome")

local logo = {
    "█▀▄ █▀█ █ █ █▀▄ █   █▀▀ ▀█▀ ▄▀█ █▀█",
    "█▄▀ █▄█ █▄█ █▄▀ █▄▄ ██▄  █  █▀█ █▀▀",
}

local content = {
    { "", "DoubleTapMuted" },

    { logo[1], "DoubleTapLogo" },
    { logo[2], "DoubleTapLogo" },

    { "", "DoubleTapMuted" },
    { "N A T I V E  K E Y B O A R D  E X T E N S I O N",
        "DoubleTapMuted" },

    { "", "DoubleTapMuted" },
    { "KITTY  /  NEOVIM  /  PROTOCOL V2",
        "DoubleTapMuted" },

    { "", "DoubleTapMuted" },
    { string.rep("─", 54), "DoubleTapBorder" },
    { "", "DoubleTapMuted" },

    { " 01  Interactive tutorial", "DoubleTapTitle", true },
    { "     Explore gestures and verify your keyboard.",
        "DoubleTapMuted" },

    { "", "DoubleTapMuted" },

    { " 02  Development environment", "DoubleTapTitle", true },
    { "     The complete DoubleTap experience.",
        "DoubleTapMuted" },

    { "", "DoubleTapMuted" },

    { " 03  Skip welcome in future", "DoubleTapTitle", true },
    { "     Launch directly into your environment.",
        "DoubleTapMuted" },

    { "", "DoubleTapMuted" },
    { string.rep("─", 54), "DoubleTapBorder" },
    { "", "DoubleTapMuted" },

    { " ● DoubleTap ready                         [q] Exit",
        "DoubleTapSuccess" },
}

local function render(buf, win)
    if not api.nvim_buf_is_valid(buf)
        or not api.nvim_win_is_valid(win) then
        return
    end

    local width = api.nvim_win_get_width(win)
    local height = api.nvim_win_get_height(win)

    local content_width = 54

    local left = math.max(
        0,
        math.floor((width - content_width) / 2)
    )

    local top = math.max(
        0,
        math.floor((height - #content) / 2)
    )

    local padding = string.rep(" ", left)
    local lines = {}

    for _ = 1, top do
        lines[#lines + 1] = ""
    end

    for _, item in ipairs(content) do
        lines[#lines + 1] = padding .. item[1]
    end

    vim.bo[buf].modifiable = true

    api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    api.nvim_buf_clear_namespace(buf, ns, 0, -1)

    for i, item in ipairs(content) do
        local row = top + i - 1

        if #item[1] > 0 then
            api.nvim_buf_set_extmark(buf, ns, row, left, {
                end_col = left + #item[1],
                hl_group = item[2],
            })
        end

        if item[3] then
            api.nvim_buf_set_extmark(buf, ns, row, left, {
                end_col = left + 4,
                hl_group = "DoubleTapKey",
                priority = 200,
            })
        end
    end

    vim.bo[buf].modified = false
    vim.bo[buf].modifiable = false

    api.nvim_win_set_cursor(win, { top + 1, 0 })
end


function M.open(actions)
    theme.setup()

    local buf = api.nvim_create_buf(false, true)
    local win = api.nvim_get_current_win()

    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].filetype = "doubletap"

    api.nvim_win_set_buf(win, buf)

    -- Preserve the previous window appearance.
    local options = {
        number = false,
        relativenumber = false,
        cursorline = false,
        cursorcolumn = false,
        signcolumn = "no",
        foldcolumn = "0",
        wrap = false,
        list = false,
        colorcolumn = "",
        winhighlight =
            "Normal:DoubleTapBackground,"
            .. "NormalNC:DoubleTapBackground,"
            .. "EndOfBuffer:DoubleTapBackground",
    }

    local previous = {}

    for name, value in pairs(options) do
        previous[name] = api.nvim_get_option_value(name, {
            win = win,
        })

        api.nvim_set_option_value(name, value, {
            win = win,
            scope = "local",
        })
    end

    render(buf, win)

    -- Redraw when the window dimensions change.
    local group = api.nvim_create_augroup(
        "DoubleTapWelcome",
        { clear = true }
    )

    api.nvim_create_autocmd("VimResized", {
        group = group,
        callback = function()
            if api.nvim_buf_is_valid(buf)
                and api.nvim_win_is_valid(win)
                and api.nvim_win_get_buf(win) == buf then
                render(buf, win)
            end
        end,
    })

    local function restore()
        api.nvim_clear_autocmds({ group = group })

        if api.nvim_win_is_valid(win) then
            for name, value in pairs(previous) do
                api.nvim_set_option_value(name, value, {
                    win = win,
                    scope = "local",
                })
            end
        end
    end

    api.nvim_create_autocmd("BufWipeout", {
        buffer = buf,
        once = true,
        callback = restore,
    })

    local function map(key, action)
        vim.keymap.set("n", key, action, {
            buffer = buf,
            silent = true,
            nowait = true,
        })
    end

    map("1", actions.tutorial)
    map("2", actions.full)
    map("3", actions.disable_tutorial)

    map("q", function()
        vim.cmd("qa")
    end)
end

return M
