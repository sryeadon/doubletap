local config_dir = vim.fn.fnamemodify(
    debug.getinfo(1, "S").source:sub(2),
    ":p:h"
)

local marker = vim.fs.joinpath(
    assert(vim.fs.dirname(config_dir)),
    "showTutorial"
)

vim.opt.runtimepath:prepend(config_dir)

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.doubletap_enabled = true

vim.o.termguicolors = true

local function load_full()
    vim.notify("Full environment not installed yet")
end

local function show_welcome()
    require("doubletap.welcome").open({
        tutorial = function()
            require("doubletap.tutorial").open(show_welcome)
        end,

        full = load_full,

        disable_tutorial = function()
            local ok, err = vim.uv.fs_unlink(marker)

            if not ok then
                vim.notify(
                    err or "Failed to remove tutorial marker",
                    vim.log.levels.ERROR
                )
                return
            end

            load_full()
        end,
    })
end

if vim.uv.fs_stat(marker) then
    show_welcome()
else
    load_full()
end
