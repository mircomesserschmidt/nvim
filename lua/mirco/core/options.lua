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

-- reload files that Claude/Codex changed on disk (unmodified buffers reload silently)
opt.autoread = true
local function reload()
    if vim.fn.getcmdwintype() == "" and vim.fn.mode() ~= "c" then vim.cmd("silent! checktime") end
end
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermLeave", "CursorHold" }, { callback = reload })
-- the AI panels run inside Neovim, so no focus event fires while they write: also poll every second
vim.fn.timer_start(1000, function() reload() end, { ["repeat"] = -1 })

-- dedicated python for remote plugins (molten) + jupytext CLI
local nvim_py = vim.fn.expand("~/.local/share/nvim/python-venv/bin")
vim.g.python3_host_prog = nvim_py .. "/python"
-- ~/.local/share/nvim/bin first: jupytext wrapper that hides notebook metadata
vim.env.PATH = vim.fn.expand("~/.local/share/nvim/bin") .. ":" .. nvim_py .. ":" .. vim.env.PATH
