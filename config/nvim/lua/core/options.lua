local opt = vim.o

-- Interface
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.laststatus = 3
opt.showmode = false
opt.colorcolumn = "100"
opt.showmatch = true
opt.cmdheight = 1


-- Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true
opt.smartindent = true

-- Navigation
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.mouse = "a"

-- Searching
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true

-- Window management
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = "screen"

-- Persistence
opt.undofile = true
opt.confirm = true
opt.autoread = true
opt.hidden = true
opt.swapfile = true
opt.undolevels = 10000

-- System integration
opt.clipboard = "unnamedplus"

-- Performance and responsiveness
opt.updatetime = 250
opt.timeoutlen = 400

-- Completion
vim.opt.completeopt = { "menu", "menuone", "noselect" }

-- Whitespace
opt.list = true

vim.opt.listchars = {
    tab = "» ",
    trail = "·",
    nbsp = "␣",
}

vim.opt.sessionoptions = {
    "buffers",
    "curdir",
    "folds",
    "tabpages",
    "winsize",
    "winpos",
    "localoptions",
    "help",
    "skiprtp",
}
