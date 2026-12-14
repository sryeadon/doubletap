local keymap = {
    preset = "none",

    ["<Tab>"] = {
        "select_next",
        "snippet_forward",
        "fallback",
    },

    ["<S-Tab>"] = {
        "select_prev",
        "snippet_backward",
        "fallback",
    },

    ["<CR>"] = { "accept", "fallback" },
    ["<Esc>"] = { "hide", "fallback" },
    ["<Up>"] = { "select_prev", "fallback" },
    ["<Down>"] = { "select_next", "fallback" },
}

-- DoubleTap extension
if vim.g.doubletap_enabled then
    keymap["<2-S-LeftShift>"] = { "accept", "fallback" }
end

require("blink.cmp").setup({
    keymap = keymap,

    appearance = {
        nerd_font_variant = "mono",
    },

    completion = {
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 250,
        },
    },

    signature = {
        enabled = true,
    },

    sources = {
        default = {
            "lsp",
            "path",
            "snippets",
            "buffer",
        },
    },

    fuzzy = {
        implementation = "rust",
    },
})
