
local api = vim.api

local function rust_highlights()
    local groups = {
        -- Types
        ["@lsp.type.struct.rust"] = { fg = "#56B6C2" },
        ["@lsp.type.interface.rust"] = { fg = "#C678DD" },
        ["@lsp.type.enum.rust"] = { fg = "#E5C07B" },
        ["@lsp.type.enumMember.rust"] = { fg = "#E5C07B" },
        ["@lsp.type.typeParameter.rust"] = { fg = "#89DDFF" },

        -- Functions
        ["@lsp.type.function.rust"] = { fg = "#61AFEF" },
        ["@lsp.type.method.rust"] = { fg = "#82AAFF" },
        ["@lsp.type.macro.rust"] = {
            fg = "#E06C75",
            bold = true,
        },

        -- Data
        ["@lsp.type.variable.rust"] = { fg = "#ABB2BF" },
        ["@lsp.type.parameter.rust"] = { fg = "#D19A66" },
        ["@lsp.type.property.rust"] = { fg = "#98C379" },

        -- Rust-specific semantics
        ["@lsp.type.lifetime.rust"] = {
            fg = "#F78CBE",
            italic = true,
        },

        ["@lsp.type.namespace.rust"] = { fg = "#7F9DAF" },

        ["@lsp.mod.mutable.rust"] = {
            underline = true,
        },

        ["@lsp.mod.unsafe.rust"] = {
            fg = "#FF5370",
            italic = true,
        },

        -- Tree-sitter fallbacks
        ["@keyword.rust"] = { fg = "#C678DD" },
        ["@function.macro.rust"] = { fg = "#E06C75" },
        ["@type.builtin.rust"] = { fg = "#D19A66" },
        ["@attribute.rust"] = { fg = "#E5C07B" },
    }

    for name, style in pairs(groups) do
        api.nvim_set_hl(0, name, style)
    end
end

local group = api.nvim_create_augroup("CoreHighlights", {
    clear = true,
})

-- Reapply our palette whenever the theme changes
api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = rust_highlights,
})

-- Apply immediately
rust_highlights()
