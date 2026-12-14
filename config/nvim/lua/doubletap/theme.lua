local M = {}

M.colors = {
    background = "#0b1017",
    surface    = "#112d39",
    accent     = "#64e6f5",
    foreground = "#e4f3fc",
    muted      = "#70899b",
    border     = "#284451",
    success    = "#7ee787",
    warning    = "#e3b341",
}

function M.setup()
    local c = M.colors

    local groups = {
        DoubleTapBackground = {
            fg = c.foreground,
            bg = c.background,
        },
        DoubleTapLogo = {
            fg = c.accent,
            bold = true,
        },
        DoubleTapTitle = {
            fg = c.foreground,
            bold = true,
        },
        DoubleTapMuted = {
            fg = c.muted,
        },
        DoubleTapBorder = {
            fg = c.border,
        },
        DoubleTapKey = {
            fg = c.accent,
            bg = c.surface,
            bold = true,
        },
        DoubleTapSuccess = {
            fg = c.success,
        },
        DoubleTapWarning = {
            fg = c.warning,
        },
    }

    for name, attributes in pairs(groups) do
        vim.api.nvim_set_hl(0, name, attributes)
    end
end

return M
