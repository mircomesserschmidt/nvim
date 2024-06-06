vim.g.mapleader = " "

local keymap = vim.keymap

keymap.set("n", "<leader>pv", vim.cmd.Ex)
keymap.set("n", "<leader>cs", ":nohl<CR>", { desc = "Clear search highlighting" })

