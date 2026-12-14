local api = vim.api

require("nvim-treesitter").setup({})

local group = api.nvim_create_augroup("CoreTreesitter", {
    clear = true,
})

-- Structural highlighting and folding
api.nvim_create_autocmd("FileType", {
    group = group,

    pattern = {
        "rust",
        "c",
        "cpp",
        "lua",
        "python",
        "wgsl",
        "toml",
        "json",
        "yaml",
        "sh",
        "bash",
        "javascript",
        "typescript",
        "html",
        "css",
        "cmake",
        "make",
        "markdown",
    },

    callback = function(event)
        local ok = pcall(
            vim.treesitter.start,
            event.buf
        )

        if not ok then
            return
        end

        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr =
            "v:lua.vim.treesitter.foldexpr()"

        vim.wo.foldlevel = 99
    end,
})

-- Structural text objects
require("nvim-treesitter-textobjects").setup({
    select = {
        lookahead = true,
    },

    move = {
        set_jumps = true,
    },
})
