local map = vim.keymap.set
local builtin = require("telescope.builtin")

local session = vim.fn.stdpath("state") .. "/session.vim"

local search_hidden = false
local actions = {}

--------------------------------------------------
-- ACTIONS
--------------------------------------------------

-- Search configuration

local function grep_args(extra)
    local args = {}

    if search_hidden then
        args[#args + 1] = "--hidden"
    end

    vim.list_extend(args, extra or {})

    return args
end

function actions.toggle_hidden()
    search_hidden = not search_hidden

    vim.notify(
        "Hidden file search: "
        .. (search_hidden and "ON" or "OFF")
    )
end

function actions.find_files()
    builtin.find_files({
        hidden = search_hidden,
    })
end

function actions.live_grep()
    builtin.live_grep({
        additional_args = grep_args(),
    })
end

function actions.grep_word()
    builtin.grep_string({
        additional_args = grep_args(),
    })
end

-- Language-specific searching

local function grep_type(filetype)
    builtin.live_grep({
        additional_args = grep_args({
            "--type", filetype,
        }),
        prompt_title = "Search " .. filetype,
    })
end

function actions.search_rust()
    grep_type("rust")
end

function actions.search_c()
    grep_type("c")
end

function actions.search_python()
    grep_type("py")
end

function actions.search_wgsl()
    builtin.live_grep({
        additional_args = grep_args({
            "--glob", "*.wgsl",
        }),
        prompt_title = "Search WGSL",
    })
end

function actions.search_source()
    builtin.live_grep({
        additional_args = grep_args({
            "--type", "rust",
            "--type", "c",
            "--type", "cpp",
            "--type", "py",
            "--type", "lua",
            "--type", "go",
            "--type", "js",
            "--type", "ts",
            "--type-add", "shader:*.wgsl",
            "--type-add", "shader:*.glsl",
            "--type", "shader",
        }),
        prompt_title = "Search source code",
    })
end

-- Colour schemes

function actions.colorscheme()
    builtin.colorscheme({
        enable_preview = true,
    })
end

-- Clipboard

function actions.paste_command()
    local cmd = vim.fn.getreg("+")
    cmd = vim.trim(cmd):gsub("^:", "")

    if cmd == "" or cmd:find("[\r\n]") then
        return ""
    end

    return ":" .. cmd
end

-- Sessions

function actions.save_session()
    vim.fn.mkdir(vim.fn.stdpath("state"), "p")
    vim.cmd("mksession! " .. vim.fn.fnameescape(session))
    vim.notify("Session saved")
end

function actions.load_session()
    if vim.fn.filereadable(session) == 0 then
        vim.notify("No saved session", vim.log.levels.WARN)
        return
    end

    vim.cmd("source " .. vim.fn.fnameescape(session))
end

function actions.quit_session()
    actions.save_session()
    vim.cmd("qa")
end

--------------------------------------------------
-- NATIVE EDITING
--------------------------------------------------

map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

map("n", "<Esc>", "<cmd>nohlsearch<CR>", {
    desc = "Clear search highlighting",
})

--------------------------------------------------
-- FILE OPERATIONS
--------------------------------------------------

map("n", "<leader>w", "<cmd>w<CR>", {
    desc = "Save file",
})

map("n", "<leader>q", "<cmd>q<CR>", {
    desc = "Quit window",
})

map("n", "-", "<cmd>Oil<CR>", {
    desc = "Open parent directory",
})

map("n", "<leader>e", "<cmd>Oil<CR>", {
    desc = "File explorer",
})

--------------------------------------------------
-- WINDOW MANAGEMENT
--------------------------------------------------

map("n", "<leader>Wh", "<C-w>h", {
    desc = "Window left",
})

map("n", "<leader>Wj", "<C-w>j", {
    desc = "Window below",
})

map("n", "<leader>Wk", "<C-w>k", {
    desc = "Window above",
})

map("n", "<leader>Wl", "<C-w>l", {
    desc = "Window right",
})

map("n", "<leader>Wv", "<cmd>vsplit<CR>", {
    desc = "Vertical split",
})

map("n", "<leader>Ws", "<cmd>split<CR>", {
    desc = "Horizontal split",
})

map("n", "<leader>Wq", "<cmd>close<CR>", {
    desc = "Close window",
})

map("n", "<leader>Wo", "<cmd>only<CR>", {
    desc = "Keep only current window",
})

map("n", "<leader>W=", "<C-w>=", {
    desc = "Equalise windows",
})

map("n", "<leader>Wm", "<C-w>_<C-w>|", {
    desc = "Maximise window",
})

--------------------------------------------------
-- BUFFER MANAGEMENT
--------------------------------------------------

map("n", "<leader>bn", "<cmd>bnext<CR>", {
    desc = "Next buffer",
})

map("n", "<leader>bp", "<cmd>bprevious<CR>", {
    desc = "Previous buffer",
})

map("n", "<leader>bd", "<cmd>bdelete<CR>", {
    desc = "Delete buffer",
})

map("n", "<leader>bb", "<cmd>buffer #<CR>", {
    desc = "Alternate buffer",
})

--------------------------------------------------
-- SEARCH AND NAVIGATION
--------------------------------------------------

map("n", "<leader>f!", function()
    builtin.find_files({
        hidden = true,
        no_ignore = true,
    })
end, { desc = "Find files including ignored files" })

map("n", "<leader>f.", actions.toggle_hidden, {
    desc = "Toggle hidden search",
})

map("n", "<leader>ff", actions.find_files, {
    desc = "Find files",
})

map("n", "<leader>fg", actions.live_grep, {
    desc = "Search project contents",
})

map("n", "<leader>fw", actions.grep_word, {
    desc = "Find word under cursor",
})

map("n", "<leader>fb", builtin.buffers, {
    desc = "Find buffers",
})

map("n", "<leader>fr", builtin.oldfiles, {
    desc = "Recent files",
})

map("n", "<leader>fh", builtin.help_tags, {
    desc = "Search documentation",
})

map("n", "<leader>fk", builtin.keymaps, {
    desc = "Search keymaps",
})

map("n", "<leader>fc", builtin.commands, {
    desc = "Search commands",
})

map("n", "<leader>fs", builtin.resume, {
    desc = "Resume previous search",
})

map("n", "<leader>ft", builtin.git_files, {
    desc = "Find Git-tracked files",
})

map("n", "<leader>fC", actions.colorscheme, {
    desc = "Preview colour schemes",
})

--------------------------------------------------
-- SOURCE CODE SEARCH
--------------------------------------------------

map("n", "<leader>flr", actions.search_rust, {
    desc = "Search Rust",
})

map("n", "<leader>flc", actions.search_c, {
    desc = "Search C",
})

map("n", "<leader>flp", actions.search_python, {
    desc = "Search Python",
})

map("n", "<leader>flw", actions.search_wgsl, {
    desc = "Search WGSL",
})

map("n", "<leader>fa", actions.search_source, {
    desc = "Search all source code",
})

--------------------------------------------------
-- CLIPBOARD
--------------------------------------------------

map("n", "<leader>ya", ":%yank +<CR>", {
    desc = "Yank entire file to clipboard",
    silent = true,
})

map("n", "<leader>yh", "<cmd>Telescope yank_history<CR>", {
    desc = "Clipboard history",
})

map("n", "<leader>pc", actions.paste_command, {
    expr = true,
    replace_keycodes = false,
    desc = "Paste clipboard as command",
})

map({ "n", "x" }, "p", "<Plug>(YankyPutAfter)")
map({ "n", "x" }, "P", "<Plug>(YankyPutBefore)")

map("n", "[y", "<Plug>(YankyCycleForward)", {
    desc = "Cycle yank history forward",
})

map("n", "]y", "<Plug>(YankyCycleBackward)", {
    desc = "Cycle yank history backward",
})

--------------------------------------------------
-- WORKING DIRECTORY
--------------------------------------------------

map("n", "<leader>cp", "<cmd>pwd<CR>", {
    desc = "Print working directory",
})

map("n", "<leader>cd", "<cmd>cd %:p:h<CR>", {
    desc = "Set cwd to file directory",
})

map("n", "<leader>cu", "<cmd>cd ..<CR>", {
    desc = "Move cwd up",
})

map("n", "<leader>cb", "<cmd>cd -<CR>", {
    desc = "Previous working directory",
})

--------------------------------------------------
-- TERMINAL
--------------------------------------------------

map("t", "<Esc><Esc>", "<C-\\><C-n>", {
    desc = "Exit terminal mode",
})

map("n", "<leader>tt", "<cmd>terminal<CR>", {
    desc = "Open terminal",
})

--------------------------------------------------
-- SESSIONS
--------------------------------------------------

map("n", "<leader>Ss", actions.save_session, {
    desc = "Save session",
})

map("n", "<leader>Sl", actions.load_session, {
    desc = "Load session",
})

map("n", "<leader>Sq", actions.quit_session, {
    desc = "Save session and quit",
})

--------------------------------------------------
-- STRUCTURAL EDITING
--------------------------------------------------

local ts_select = require(
    "nvim-treesitter-textobjects.select"
)

local ts_move = require(
    "nvim-treesitter-textobjects.move"
)

local function textobject(query)
    return function()
        ts_select.select_textobject(query, "textobjects")
    end
end

-- Functions
map({ "x", "o" }, "af", textobject("@function.outer"),
    { desc = "Around function" })

map({ "x", "o" }, "if", textobject("@function.inner"),
    { desc = "Inside function" })

-- Parameters
map({ "x", "o" }, "aa", textobject("@parameter.outer"),
    { desc = "Around argument" })

map({ "x", "o" }, "ia", textobject("@parameter.inner"),
    { desc = "Inside argument" })

-- Classes
map({ "x", "o" }, "ac", textobject("@class.outer"),
    { desc = "Around class" })

map({ "x", "o" }, "ic", textobject("@class.inner"),
    { desc = "Inside class" })

-- Structural navigation
local function structural_jump(query, forward)
    return function()
        if forward then
            ts_move.goto_next_start(query, "textobjects")
        else
            ts_move.goto_previous_start(query, "textobjects")
        end
    end
end

map({ "n", "x", "o" }, "]f",
    structural_jump("@function.outer", true),
    { desc = "Next function" })

map({ "n", "x", "o" }, "[f",
    structural_jump("@function.outer", false),
    { desc = "Previous function" })

map({ "n", "x", "o" }, "]c",
    structural_jump("@class.outer", true),
    { desc = "Next class" })

map({ "n", "x", "o" }, "[c",
    structural_jump("@class.outer", false),
    { desc = "Previous class" })

--------------------------------------------------
-- LANGUAGE INTELLIGENCE
--------------------------------------------------

local lsp = vim.lsp
local diagnostic = vim.diagnostic

local lsp_group = vim.api.nvim_create_augroup(
    "CoreLspKeymaps", { clear = true }
)

vim.api.nvim_create_autocmd("LspAttach", {
    group = lsp_group,

    callback = function(event)
        local client = lsp.get_client_by_id(
            event.data.client_id
        )

        if not client then
            return
        end

        local function lmap(keys, action, description)
            map("n", keys, action, {
                buffer = event.buf,
                desc = description,
            })
        end

        -- Semantic navigation
        lmap("gd", builtin.lsp_definitions,
            "Go to definitions")

        lmap("gD", lsp.buf.declaration,
            "Go to declaration")

        lmap("gi", builtin.lsp_implementations,
            "Go to implementation")

        lmap("gr", builtin.lsp_references,
            "Find references")

        lmap("gy", builtin.lsp_type_definitions,
            "Go to type definition")

        lmap("K", lsp.buf.hover,
            "Documentation")

        -- Refactoring
        lmap("<leader>lr", lsp.buf.rename,
            "Rename symbol")

        lmap("<leader>la", lsp.buf.code_action,
            "Code actions")

        -- Function tracing
        lmap("<leader>li", builtin.lsp_incoming_calls,
            "Incoming calls")

        lmap("<leader>lo", builtin.lsp_outgoing_calls,
            "Outgoing calls")

        -- Symbol navigation
        lmap("<leader>ls", builtin.lsp_document_symbols,
            "Document symbols")

        lmap("<leader>lw",
            builtin.lsp_dynamic_workspace_symbols,
            "Workspace symbols")

        -- Diagnostics
        lmap("<leader>ld", builtin.diagnostics,
            "List diagnostics")

        lmap("<leader>le", diagnostic.open_float,
            "Inspect diagnostic")

        lmap("]d", function()
            diagnostic.jump({
                count = 1,
                float = true,
            })
        end, "Next diagnostic")

        lmap("[d", function()
            diagnostic.jump({
                count = -1,
                float = true,
            })
        end, "Previous diagnostic")

        -- Formatting
        lmap("<leader>lf", function()
            lsp.buf.format({
                bufnr = event.buf,
                async = true,
            })
        end, "Format source")

        -- Inlay hints
        if client:supports_method(
            "textDocument/inlayHint"
        ) then
            lmap("<leader>lh", function()
                local filter = { bufnr = event.buf }

                lsp.inlay_hint.enable(
                    not lsp.inlay_hint.is_enabled(filter),
                    filter
                )
            end, "Toggle inlay hints")
        end
    end,
})


--------------------------------------------------
-- DOUBLETAP
--------------------------------------------------

if vim.g.doubletap_enabled then

    -- Standalone Shift: project discovery

    map("n", "<2-S-LeftShift>", actions.find_files,
        { desc = "Find files" })

    map("n", "<2-S-RightShift>", actions.live_grep,
        { desc = "Search project contents" })


    -- Standalone Control: code navigation

    map("n", "<2-C-LeftControl>", builtin.buffers,
        { desc = "Find buffers" })

    map("n", "<2-C-RightControl>",
        builtin.lsp_document_symbols,
        { desc = "Document symbols" })


    -- Standalone Alt: navigation history

    map("n", "<2-A-LeftAlt>", "<cmd>buffer #<CR>",
        { desc = "Alternate buffer" })

    map("n", "<2-A-RightAlt>", builtin.oldfiles,
        { desc = "Recent files" })


    -- Standalone Command: editor tools

    map("n", "<2-D-LeftSuper>", builtin.commands,
        { desc = "Command palette" })

    map("n", "<2-D-RightSuper>",
        "<cmd>Telescope yank_history<CR>",
        { desc = "Clipboard history" })


    -- File management

    map({ "n", "i", "x" }, "<2-C-s>", "<cmd>w<CR>",
        { desc = "Save file" })

    map("n", "<2-C-w>", "<cmd>bdelete<CR>",
        { desc = "Close buffer" })


    -- Window navigation

    map("n", "<2-C-h>", "<C-w>h",
        { desc = "Window left" })

    map("n", "<2-C-j>", "<C-w>j",
        { desc = "Window below" })

    map("n", "<2-C-k>", "<C-w>k",
        { desc = "Window above" })

    map("n", "<2-C-l>", "<C-w>l",
        { desc = "Window right" })


    -- Buffer navigation

    map("n", "<2-C-n>", "<cmd>bnext<CR>",
        { desc = "Next buffer" })

    map("n", "<2-C-b>", "<cmd>bprevious<CR>",
        { desc = "Previous buffer" })


    -- Clipboard

    map("n", "<2-C-p>", actions.paste_command, {
        expr = true,
        replace_keycodes = false,
        desc = "Paste clipboard as command",
    })

    map("n", "<2-C-y>", ":%yank +<CR>", {
        desc = "Yank entire file",
        silent = true,
    })


    -- Terminal

    map("n", "<2-C-t>", "<cmd>terminal<CR>",
        { desc = "Open terminal" })

end
