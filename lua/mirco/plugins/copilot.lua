return {
    "github/copilot.vim",
    init = function()
        -- Disable default Tab key mapping (must be set before the plugin loads)
        vim.g.copilot_no_tab_map = true
    end,
    config = function ()
        -- Custom keybindings for Copilot (insert mode)
        vim.keymap.set("i", "<C-J>", "<Plug>(copilot-accept-word)")                                     -- Accept one word
        vim.keymap.set("i", "<C-K>", 'copilot#Accept("")', { expr = true, replace_keycodes = false }) -- Accept whole suggestion
        vim.keymap.set("i", "<C-L>", "<Plug>(copilot-next)")                                            -- Next suggestion
    end
}
