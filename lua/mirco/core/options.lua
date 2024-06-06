local opt = vim.opt

opt.relativenumber = true
opt.number = true

-- tabs & identation
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- search settings
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

opt.wrap = true

opt.swapfile = false
opt.backup = false
opt.undodir = vim.fn.expand("~/config/nvim/undodir")
opt.undofile = true

print("Undo directory: " .. vim.opt.undodir:get()[1])

opt.scrolloff = 8
opt.updatetime = 50

-- cursorline
opt.cursorline = true

-- to enable e.g. tokyonight color scheme
opt.termguicolors = true
opt.signcolumn = "yes"

-- for seamless clipboard 
opt.clipboard:append("unnamedplus")
