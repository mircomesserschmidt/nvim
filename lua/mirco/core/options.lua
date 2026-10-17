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
opt.undofile = true -- undo history is kept in ~/.local/state/nvim/undo

opt.scrolloff = 8
opt.updatetime = 50

-- cursorline
opt.cursorline = true

-- to enable e.g. tokyonight color scheme
opt.termguicolors = true
opt.signcolumn = "yes"

-- for seamless clipboard
opt.clipboard:append("unnamedplus")

-- netrw (<leader>pv, nvim .): show relative line numbers too
vim.g.netrw_bufsettings = "noma nomod nu rnu nobl nowrap ro"

-- reload files that Claude/Codex changed in another tmux pane
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
    callback = function()
        if vim.fn.getcmdwintype() == "" then vim.cmd.checktime() end
    end,
})
