-- Keep / revert changes (from Claude, Codex or yourself), using git's staging area as the checkpoint:
--   staged   = kept       (<leader>hk hunk, <leader>hK file, <leader>hA everything = new checkpoint)
--   unstaged = to review  (shown in the sign column; <leader>hr / <leader>hR revert hunk / file)
-- Workflow: <leader>hA before prompting, then ]h through the AI's changes and keep or revert each.
return {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
        on_attach = function(buf)
            local gs = require("gitsigns")
            local function map(mode, lhs, rhs, desc)
                vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
            end
            local function range() return { vim.fn.line("."), vim.fn.line("v") } end

            map("n", "]h", function() gs.nav_hunk("next") end, "Next change")
            map("n", "[h", function() gs.nav_hunk("prev") end, "Previous change")
            map("n", "<leader>hp", gs.preview_hunk_inline, "Preview change")
            map("n", "<leader>hd", gs.diffthis, "Diff file against last keep")
            map("n", "<leader>hk", gs.stage_hunk, "Keep change (again: undo keep)")
            map("x", "<leader>hk", function() gs.stage_hunk(range()) end, "Keep selected lines")
            map("n", "<leader>hr", gs.reset_hunk, "Revert change")
            map("x", "<leader>hr", function() gs.reset_hunk(range()) end, "Revert selected lines")
            map("n", "<leader>hK", gs.stage_buffer, "Keep all changes in file")
            map("n", "<leader>hR", gs.reset_buffer, "Revert all changes in file")
        end,
    },
    keys = {
        { "<leader>hl", function() require("gitsigns").setqflist("all") end, desc = "List all unreviewed changes" },
        {
            "<leader>hA",
            function()
                vim.cmd("silent! wall")
                local res = vim.system({ "git", "add", "-A" }, { text = true }):wait()
                if res.code ~= 0 then
                    return vim.notify(vim.trim(res.stderr), vim.log.levels.ERROR)
                end
                require("gitsigns").refresh()
                vim.notify("Kept all changes (checkpoint)")
            end,
            desc = "Keep everything (new checkpoint)",
        },
        {
            "<leader>hX",
            function()
                if vim.fn.confirm("Revert ALL unkept changes in the repo?", "&Yes\n&No", 2) ~= 1 then return end
                local res = vim.system({ "git", "restore", ":/" }, { text = true }):wait()
                if res.code ~= 0 then
                    return vim.notify(vim.trim(res.stderr), vim.log.levels.ERROR)
                end
                vim.cmd.checktime()
                vim.notify("Reverted everything to the last checkpoint (new files are left alone)")
            end,
            desc = "Revert everything to last checkpoint",
        },
    },
}
