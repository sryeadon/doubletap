-- Native Neovim LSP configuration

local lsp = vim.lsp
local diagnostic = vim.diagnostic

-- Diagnostic presentation
diagnostic.config({
    virtual_text = {
        spacing = 4,
        prefix = "●",
    },

    signs = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,

    float = {
        border = "rounded",
        source = true,
    },
})

-- Advertise completion capabilities
lsp.config("*", {
    capabilities = require("blink.cmp")
        .get_lsp_capabilities(),
})

-- Enable language servers
lsp.enable({
    "rust_analyzer",
    "clangd",
    "lua_ls",
    "basedpyright",
    "wgsl_analyzer",
})
