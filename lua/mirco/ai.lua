-- Claude Code / Codex in a tmux pane to the right of Neovim (Neovim must run inside tmux).
--   toggle: start the tool, hide its pane (it keeps running), show it again
--   send:   type "file" or "file:10-20" into the tool's prompt (you add the question)
-- Panes are tagged with tmux options, so they are found again after restarting Neovim.
local M = {}

local width = "40%"
local cmds = {
    claude = "claude --ide", -- --ide: connect to this Neovim (claudecode.nvim)
    codex = "codex",
}

local function tmux(...)
    local res = vim.system({ "tmux", ... }, { text = true }):wait()
    if res.code == 0 then return vim.trim(res.stdout) end
end

local function in_tmux()
    if vim.env.TMUX_PANE then return true end
    vim.notify("Start Neovim inside tmux to use Claude/Codex panes", vim.log.levels.WARN)
end

-- pane of `name` that was started from this Neovim's pane
local function find(name)
    local panes = tmux("list-panes", "-s", "-F", "#{pane_id} #{@ai_tool} #{@ai_owner}") or ""
    for line in panes:gmatch("[^\n]+") do
        local id, tool, owner = line:match("^(%S+) (%S+) (%S+)$")
        if tool == name and owner == vim.env.TMUX_PANE then return id end
    end
end

local function visible(id)
    local win = "#{window_id}"
    return tmux("display", "-p", "-t", id, win) == tmux("display", "-p", "-t", vim.env.TMUX_PANE, win)
end

local function spawn(name)
    local cmd = cmds[name]
    if vim.fn.executable(cmd:match("^%S+")) == 0 then
        return vim.notify(cmd:match("^%S+") .. " is not installed", vim.log.levels.ERROR)
    end
    local id = tmux("split-window", "-h", "-l", width, "-t", vim.env.TMUX_PANE,
        "-c", vim.fn.getcwd(), "-P", "-F", "#{pane_id}", cmd)
    if not id then return end
    tmux("set-option", "-p", "-t", id, "@ai_tool", name)
    tmux("set-option", "-p", "-t", id, "@ai_owner", vim.env.TMUX_PANE)
    return id
end

-- show the pane (bring it back if hidden) and focus it
local function show(id)
    if visible(id) then
        tmux("select-pane", "-t", id)
    else
        tmux("join-pane", "-h", "-l", width, "-s", id, "-t", vim.env.TMUX_PANE)
    end
end

function M.toggle(name)
    if not in_tmux() then return end
    local id = find(name)
    if not id then
        spawn(name)
    elseif visible(id) then
        tmux("break-pane", "-d", "-s", id, "-n", name) -- hide, keeps running in a background window
    else
        show(id)
    end
end

function M.focus(name)
    if not in_tmux() then return end
    local id = find(name)
    if id then show(id) else spawn(name) end
end

function M.send(name)
    if not in_tmux() then return end
    local text = vim.fn.expand("%:.")
    if text == "" then return end
    if vim.fn.mode():match("[vV\22]") then
        local s, e = vim.fn.line("v"), vim.fn.line(".")
        if s > e then s, e = e, s end
        text = ("%s:%d-%d"):format(text, s, e)
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    end

    local id, delay = find(name), 0
    if not id then
        id, delay = spawn(name), 1500 -- give the tool time to start
    end
    if not id then return end
    vim.defer_fn(function()
        tmux("send-keys", "-t", id, "-l", text .. " ")
        show(id)
    end, delay)
end

return M
