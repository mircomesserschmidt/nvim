vim.g.mapleader = " "

local keymap = vim.keymap

keymap.set("n", "<leader>pv", vim.cmd.Ex)
keymap.set("n", "<leader>cs", ":nohl<CR>", { desc = "Clear search highlighting" })


-- Claude/Codex panels (terminals): <C-h> back to the code, <C-\><C-n> normal mode to scroll/copy;
-- <C-w>l from the code goes back to the panel, ready to type
keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Leave AI panel" })
-- <C-w> window commands work in the panel too (so <C-w> no longer deletes a word in
-- the prompt: use <M-BS> for that)
keymap.set("t", "<C-w>", "<C-\\><C-n><C-w>", { desc = "Window command from AI panel" })
vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    callback = function()
        if vim.bo.buftype == "terminal" then vim.cmd.startinsert() end
    end,
})
