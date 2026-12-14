
local api = vim.api

local group = api.nvim_create_augroup("CoreEvents", {
    clear = true,
})

api.nvim_create_autocmd({
    "FocusGained",
    "BufEnter",
    "TermClose",
}, {
    group = group,
    callback = function()
        vim.cmd("checktime")
    end,
})

-- Highlight copied text briefly
api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
        vim.hl.on_yank({
            timeout = 150,
        })
    end,
})

api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(event)
        local mark = api.nvim_buf_get_mark(event.buf, '"')
        local count = api.nvim_buf_line_count(event.buf)

        if mark[1] > 0 and mark[1] <= count then
            api.nvim_win_set_cursor(0, mark)
        end
    end,
})

-- Remove line numbers in :terminals
api.nvim_create_autocmd("TermOpen", {
    group = group,
    callback = function()
        vim.opt_local.number = false
        vim.opt_local.relativenumber = false
        vim.opt_local.signcolumn = "no"
    end,
})

-- Use tabs for Makefiles
api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "make",
    callback = function()
        vim.opt_local.expandtab = false
        vim.opt_local.tabstop = 8
        vim.opt_local.shiftwidth = 8
    end,
})
