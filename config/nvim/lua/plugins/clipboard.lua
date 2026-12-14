local yanky = require("yanky")
local telescope = require("telescope")

yanky.setup({
    ring = {
        history_length = 100,
        storage = "shada",
    },
    system_clipboard = {
        sync_with_ring = true,
    },
})

telescope.load_extension("yank_history")
