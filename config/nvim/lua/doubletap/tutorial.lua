local M = {}

local api = vim.api
local theme = require("doubletap.theme")
local gestures = require("doubletap.gestures")

local ns = api.nvim_create_namespace("doubletap.tutorial")

vim.on_key(function(key, typed)
    if typed and typed ~= "" then
        vim.notify("Received: " .. vim.fn.keytrans(typed))
    end
end, ns)

local function create_state()
    local state = {
        counts = {},
        total = 0,
        completed = 0,
        last = nil,
    }

    for _, group in ipairs(gestures) do
        for _, gesture in ipairs(group.keys) do
            state.counts[gesture[1]] = 0
            state.total = state.total + 1
        end
    end

    return state
end

local function register_detection(state, gesture)
    local key = gesture[1]

    if state.counts[key] == 0 then
        state.completed = state.completed + 1
    end

    state.counts[key] = state.counts[key] + 1
    state.last = gesture[2]
end

local function build_content(state)
    local content = {}

    local function add(text, highlight)
        content[#content + 1] = {
            text,
            highlight or "DoubleTapTitle",
        }
    end

    local bar_width = 30

    local filled = math.floor(
        state.completed / state.total * bar_width
    )

    local progress =
        string.rep("█", filled)
        .. string.rep("░", bar_width - filled)

    add("DOUBLETAP / TUTORIAL", "DoubleTapLogo")
    add("")
    add("Perform each gesture to verify native detection.",
        "DoubleTapMuted")
    add("")

    add(string.format(
        "%s  %02d / %02d",
        progress,
        state.completed,
        state.total
    ), "DoubleTapLogo")

    add("")

    for _, group in ipairs(gestures) do
        add(string.rep("─", 54), "DoubleTapBorder")
        add(group.title, "DoubleTapMuted")
        add("")

        for _, gesture in ipairs(group.keys) do
            local count = state.counts[gesture[1]]
            local passed = count > 0
            local symbol = passed and "✓" or "○"

            add(string.format(
                " %s  %-40s %4d",
                symbol,
                gesture[2],
                count
            ), passed and "DoubleTapSuccess"
                or "DoubleTapTitle")
        end

        add("")
    end

    add(string.rep("─", 54), "DoubleTapBorder")

    if state.completed == state.total then
        add("✓ All gestures verified", "DoubleTapSuccess")
    elseif state.last then
        add("● Last detected: " .. state.last,
            "DoubleTapSuccess")
    else
        add("○ Awaiting keyboard input", "DoubleTapMuted")
    end

    add("")
    add("[r] Reset       [Esc] Return       [q] Exit",
        "DoubleTapMuted")

    return content
end

local function render(buf, win, state)
    if not api.nvim_buf_is_valid(buf)
        or not api.nvim_win_is_valid(win) then
        return
    end

    local content = build_content(state)

    local width = api.nvim_win_get_width(win)
    local height = api.nvim_win_get_height(win)

    local left = math.max(
        0, math.floor((width - 54) / 2)
    )

    local top = math.max(
        0, math.floor((height - #content) / 2)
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
        if #item[1] > 0 then
            api.nvim_buf_set_extmark(
                buf, ns, top + i - 1, left, {
                    end_col = left + #item[1],
                    hl_group = item[2],
                }
            )
        end
    end

    vim.bo[buf].modified = false
    vim.bo[buf].modifiable = false

    api.nvim_win_set_cursor(win, { top + 1, 0 })
end

function M.open(on_back)
    theme.setup()

    local state = create_state()
    local buf = api.nvim_create_buf(false, true)
    local win = api.nvim_get_current_win()

    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].filetype = "doubletap"

    api.nvim_win_set_buf(win, buf)

    local options = {
        number = false,
        relativenumber = false,
        cursorline = false,
        signcolumn = "no",
        foldcolumn = "0",
        wrap = false,
        list = false,
        fillchars = "eob: ",
        winhighlight =
            "Normal:DoubleTapBackground,"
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

    local function redraw()
        render(buf, win, state)
    end

    local function map(key, action)
        vim.keymap.set("n", key, action, {
            buffer = buf,
            silent = true,
            nowait = true,
        })
    end

    for _, group in ipairs(gestures) do
        for _, gesture in ipairs(group.keys) do
            map(gesture[1], function()
                register_detection(state, gesture)
                redraw()
            end)
        end
    end

    map("r", function()
        state = create_state()
        redraw()
    end)

    map("<Esc>", on_back)

    map("q", function()
        vim.cmd("qa")
    end)

    local resize = api.nvim_create_autocmd("VimResized", {
        callback = function()
            if api.nvim_buf_is_valid(buf)
                and api.nvim_win_is_valid(win)
                and api.nvim_win_get_buf(win) == buf then
                redraw()
            end
        end,
    })

    api.nvim_create_autocmd("BufWipeout", {
        buffer = buf,
        once = true,
        callback = function()
            api.nvim_del_autocmd(resize)

            if api.nvim_win_is_valid(win) then
                for name, value in pairs(previous) do
                    api.nvim_set_option_value(name, value, {
                        win = win,
                        scope = "local",
                    })
                end
            end
        end,
    })

    redraw()
end

return M
