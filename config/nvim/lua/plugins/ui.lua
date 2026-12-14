-- Colour Scheme
require("tokyonight").setup({
    style = "night",
    transparent = false,
    styles = {
        comments = { italic = true },
        functions = { bold = true },
    },
})

-- vim.cmd.colorscheme("mush-dark")

-- File icons
require("nvim-web-devicons").setup({
    default = true,
})

-- Status bar
require("lualine").setup({
    options = {
        theme = "auto",
        globalstatus = true,
        icons_enabled = true,
    },

    sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = {
            {
                function()
                    return vim.fn.fnamemodify(
                        vim.fn.getcwd(), ":~"
                    )
                end,
                icon = "",
            },
            { "filename", path = 1 },
        },
        lualine_x = {
            "encoding",
            "fileformat",
            "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
    },
})

-- Keyboard discovery
local wk = require("which-key")

wk.setup({
    preset = "modern",
    delay = 300,
})

wk.add({
    { "<leader>b", group = "Buffers" },
    { "<leader>s", group = "Splits" },
    { "<leader>t", group = "Terminal" },
    { "<leader>f", group = "Find" },
    { "<leader>c", group = "Working directory" },
    { "<leader>l", group = "Language intelligence" },
    { "<leader>y", group = "Clipboard" },
    { "<leader>fl", group = "Search by language" },
    { "<leader>r", group = "Rust toolchain" },
    { "<leader>W", group = "Window" },
    { "<leader>S", group = "Session" },
})
