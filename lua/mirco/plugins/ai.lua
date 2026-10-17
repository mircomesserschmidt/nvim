-- Claude Code + Codex, each in a tmux pane next to Neovim (pane logic: lua/mirco/ai.lua).
-- claudecode.nvim lets Claude see your open file/selection and shows its edits as diffs here:
-- :w (or <leader>cy) accepts a diff, :q (or <leader>cn) rejects it.
-- Codex has no Neovim plugin; it edits the files directly and Neovim reloads them.
local ai = require("mirco.ai")

return {
    "coder/claudecode.nvim",
    event = "VeryLazy", -- start early so `claude --ide` finds this Neovim
    opts = {
        terminal = { provider = "none" }, -- Claude runs in a tmux pane, not inside Neovim
    },
    config = function(_, opts)
        require("claudecode").setup(opts)
        -- after <leader>cs, jump to the Claude pane
        vim.api.nvim_create_autocmd("User", {
            pattern = "ClaudeCodeSendComplete",
            callback = function() ai.focus("claude") end,
        })
    end,
    keys = {
        { "<leader>cc", function() ai.toggle("claude") end, desc = "Claude: toggle pane" },
        { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Claude: send selection" },
        { "<leader>cy", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
        { "<leader>cn", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
        { "<leader>xx", function() ai.toggle("codex") end, desc = "Codex: toggle pane" },
        { "<leader>xs", function() ai.send("codex") end, mode = { "n", "x" }, desc = "Codex: send file/lines" },
    },
}
