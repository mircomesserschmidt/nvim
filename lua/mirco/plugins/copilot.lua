return {
    "github/copilot.vim",
    config = function ()
        -- Disable default Tab key mapping
        vim.g.copilot_no_tab_map = true
        -- Custom keybindings for Copilot
        -- 
        vim.api.nvim_set_keymap("i", "<C-J>", 'copilot#AcceptWord("<CR>")', { silent = true, expr = true }) -- Accept one word
        vim.api.nvim_set_keymap("i", "<C-K>", 'copilot#Accept("<CR>")', { silent = true, expr = true })   -- Accept whole suggestion
        vim.api.nvim_set_keymap("i", "<C-L>", 'copilot#Next("<CR>")', { silent = true, expr = true }) -- Previous suggestion
        vim.api.nvim_set_keymap("i", "<C-Ö>", 'copilot#Previous("<CR>")', { silent = true, expr = true }) -- Next suggestion
    end
}
