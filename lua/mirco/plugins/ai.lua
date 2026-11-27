-- Claude Code + Codex, each in a terminal panel on the right side of Neovim.
-- Claude (claudecode.nvim) sees your open file/selection and shows each edit as a diff first:
-- :w (or <leader>cy) accepts it, :q (or <leader>cn) rejects it.
-- Codex (panel logic: lua/mirco/ai.lua) edits files directly; review those with gitsigns.lua.
local ai = require("mirco.ai")

return {
    "coder/claudecode.nvim",
    event = "VeryLazy",
    opts = {
        terminal = {
            provider = "native",
            split_side = "right",
            split_width_percentage = 0.4,
        },
        focus_after_send = true, -- <leader>cs / <leader>cb jump into the Claude panel
    },
    keys = {
        { "<leader>cc", "<cmd>ClaudeCode<cr>", desc = "Claude: toggle panel" },
        { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Claude: send selection" },
        { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: add current file" },
        { "<leader>cm", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude: choose model" },
        { "<leader>cy", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
        { "<leader>cn", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: reject diff" },
        { "<leader>xx", ai.toggle, desc = "Codex: toggle panel" },
        { "<leader>xs", ai.send, mode = { "n", "x" }, desc = "Codex: send file/lines" },
    },
}
