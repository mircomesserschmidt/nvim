-- Codex in a terminal panel on the right side of Neovim (Claude gets its panel from claudecode.nvim).
--   toggle: start Codex, hide the panel (Codex keeps running), show it again
--   send:   type "file" or "file:10-20" into Codex's prompt (you add the question)
-- Codex edits files on disk; Neovim reloads them (core/options.lua) and gitsigns marks the changes.
local M = {}

local width = 0.4 -- share of the screen
local term = {} -- buf, win, job of the running Codex

local function has_buf() return term.buf and vim.api.nvim_buf_is_valid(term.buf) end
local function has_win() return term.win and vim.api.nvim_win_is_valid(term.win) end

local function open_win()
    vim.cmd("botright vsplit")
    term.win = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_width(term.win, math.floor(vim.o.columns * width))
    vim.wo[term.win].winfixwidth = true
end

local function start()
    if vim.fn.executable("codex") == 0 then
        vim.notify("codex is not installed", vim.log.levels.ERROR)
        return false
    end
    open_win()
    term.buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_win_set_buf(term.win, term.buf)
    term.job = vim.fn.jobstart({ "codex" }, {
        term = true,
        cwd = vim.fn.getcwd(),
        on_exit = function()
            vim.schedule(function()
                if has_win() and #vim.api.nvim_tabpage_list_wins(0) > 1 then
                    vim.api.nvim_win_close(term.win, true)
                end
                if has_buf() then vim.api.nvim_buf_delete(term.buf, { force = true }) end
                term = {}
            end)
        end,
    })
    vim.cmd.startinsert()
    return true
end

-- show the panel (start Codex if needed) and focus it
local function show()
    if has_win() then
        vim.api.nvim_set_current_win(term.win)
    elseif has_buf() then
        open_win()
        vim.api.nvim_win_set_buf(term.win, term.buf)
    else
        return start()
    end
    vim.cmd.startinsert()
    return true
end

function M.toggle()
    if has_win() then
        vim.api.nvim_win_hide(term.win)
    else
        show()
    end
end

function M.send()
    local text = vim.fn.expand("%:.")
    if text == "" then return end
    if vim.fn.mode():match("[vV\22]") then
        local s, e = vim.fn.line("v"), vim.fn.line(".")
        if s > e then s, e = e, s end
        text = ("%s:%d-%d"):format(text, s, e)
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    end

    local delay = has_buf() and 0 or 1500 -- give a fresh Codex time to start
    if not show() then return end
    vim.defer_fn(function()
        if term.job then vim.api.nvim_chan_send(term.job, text .. " ") end
    end, delay)
end

return M
