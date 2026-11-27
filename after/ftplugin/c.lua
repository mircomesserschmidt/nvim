-- C: compile the current file with clang and run it in a terminal split below.
-- The binary lands next to the source (main.c -> ./main).

local function compile_cmd()
    local src = vim.fn.expand("%:p")
    local bin = vim.fn.expand("%:p:r")
    return string.format("cc -std=c17 -Wall -Wextra -g %s -o %s -lm",
        vim.fn.shellescape(src), vim.fn.shellescape(bin)), bin
end

local function in_terminal(cmd)
    vim.cmd("write")
    vim.cmd("botright 15split")
    vim.cmd.terminal(cmd)
    vim.cmd.startinsert()
end

-- compile errors go to the quickfix list (:copen, ]q [q to jump between them)
local function build()
    vim.cmd("write")
    local cmd = compile_cmd()
    vim.opt_local.makeprg = cmd
    vim.cmd("silent make!")
    if #vim.fn.getqflist() > 0 then
        vim.cmd("copen")
    else
        vim.cmd("cclose")
        vim.notify("Build OK")
    end
end

local function run()
    local cmd, bin = compile_cmd()
    in_terminal(cmd .. " && " .. vim.fn.shellescape(bin))
end

local function debug()
    local cmd, bin = compile_cmd()
    in_terminal(cmd .. " && lldb " .. vim.fn.shellescape(bin))
end

vim.keymap.set("n", "<leader>rr", run, { buffer = true, desc = "C: compile & run" })
vim.keymap.set("n", "<leader>rb", build, { buffer = true, desc = "C: compile (errors -> quickfix)" })
vim.keymap.set("n", "<leader>rd", debug, { buffer = true, desc = "C: compile & debug in lldb" })
