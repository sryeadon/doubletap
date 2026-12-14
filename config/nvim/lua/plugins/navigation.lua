local telescope = require("telescope")
local oil = require("oil")

oil.setup({
    default_file_explorer = true,
    columns = {
        "icon",
        "permissions",
        "size",
    },
    view_options = {
        show_hidden = true,
    },
})

telescope.setup({
    defaults = {
        sorting_strategy = "ascending",
        layout_strategy = "horizontal",

        layout_config = {
            prompt_position = "top",
            width = 0.90,
            height = 0.85,
            preview_width = 0.55,
        },

        file_ignore_patterns = {
            "target/",
            "node_modules/",
            "%.git/",
            "%.glb$",
            "%.mesh$",
        },
    },
})
