-- Jupyter notebooks in nvim:
-- jupytext opens .ipynb as markdown, render-markdown draws it, molten runs the code,
-- quarto/otter give LSP + "run cell" inside the ```python blocks.

-- start a kernel and pull in the outputs stored in the notebook
local function init_notebook(ev)
    vim.schedule(function()
        local ok, nb = pcall(function()
            local f = assert(io.open(ev.file, "r"))
            local data = vim.json.decode(f:read("a"))
            f:close()
            return data
        end)
        if not ok then nb = {} end

        local name = vim.tbl_get(nb, "metadata", "kernelspec", "name")
        if not vim.tbl_contains(vim.fn.MoltenAvailableKernels(), name) then
            name = "ml" -- ~/Developer/ML/.venv
        end
        vim.cmd("MoltenInit " .. name)

        -- importing an output-less notebook puts "Out[_]: Never Run" under every cell
        local has_outputs = vim.iter(nb.cells or {}):any(function(c)
            return c.outputs ~= nil and #c.outputs > 0
        end)
        if has_outputs then
            pcall(vim.cmd, "MoltenImportOutput")
        end
    end)
end

-- ruff-format every ```python cell. The notebook buffer is markdown and otter's LSP
-- can't format, so the cells go to ruff as an in-memory .ipynb: that way it
-- understands magics (%matplotlib, %%time, !pip) instead of failing on them.
local function format_notebook()
    if vim.fn.executable("ruff") == 0 then
        vim.notify("ruff not found: run :MasonInstall ruff", vim.log.levels.ERROR)
        return
    end
    local buf = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

    local cells, start = {}, nil -- { first, last } code line of each cell, 1-indexed
    for i, l in ipairs(lines) do
        if not start and l:match("^```python%s*$") then
            start = i + 1
        elseif start and l:match("^```%s*$") then
            table.insert(cells, { start, i - 1 })
            start = nil
        end
    end
    if #cells == 0 then return end

    local nb = {
        cells = vim.tbl_map(function(c)
            return {
                cell_type = "code",
                source = table.concat(vim.list_slice(lines, c[1], c[2]), "\n"),
                metadata = vim.empty_dict(),
                outputs = {},
                execution_count = vim.NIL,
            }
        end, cells),
        metadata = { language_info = { name = "python" } },
        nbformat = 4,
        nbformat_minor = 5,
    }
    -- --stdin-filename: picks up a ruff.toml / pyproject.toml next to the notebook
    local res = vim.system(
        { "ruff", "format", "--stdin-filename", vim.api.nvim_buf_get_name(buf), "-" },
        { stdin = vim.json.encode(nb), text = true }
    ):wait()
    if res.code ~= 0 then
        -- e.g. "Failed to parse x.ipynb:3:2:1: ..." = cell 3, line 2
        vim.notify(vim.trim(res.stderr), vim.log.levels.ERROR)
        return
    end

    local formatted = vim.json.decode(res.stdout).cells
    -- bottom-up, so replacing a cell doesn't shift the ones above it;
    -- undojoin: one `u` undoes the whole format, not one cell at a time
    local changed = false
    for i = #cells, 1, -1 do
        local src = formatted[i].source
        if type(src) == "table" then src = table.concat(src) end
        local new = src == "" and {} or vim.split(src, "\n")
        local first, last = cells[i][1], cells[i][2]
        if not vim.deep_equal(new, vim.list_slice(lines, first, last)) then
            if changed then vim.cmd("silent! undojoin") end
            vim.api.nvim_buf_set_lines(buf, first - 1, last, false, new)
            changed = true
        end
    end
end

return {
    {
        "GCBallesteros/jupytext.nvim",
        lazy = false, -- must be loaded before an .ipynb is opened
        opts = { style = "markdown", output_extension = "md", force_ft = "markdown" },
        config = function(_, opts)
            -- jupytext json-decodes the file and needs metadata.kernelspec, so an empty
            -- (`touch`ed) or not-yet-existing notebook errors: give it a minimal one first.
            -- Registered before jupytext's own BufReadCmd, so it runs first.
            vim.api.nvim_create_autocmd("BufReadCmd", {
                pattern = "*.ipynb",
                callback = function(ev)
                    if vim.fn.getfsize(ev.file) > 0 then return end
                    local nb = {
                        cells = {},
                        metadata = {
                            kernelspec = { name = "python3", display_name = "Python 3", language = "python" },
                            language_info = { name = "python" },
                        },
                        nbformat = 4,
                        nbformat_minor = 5,
                    }
                    vim.fn.writefile({ vim.json.encode(nb) }, ev.file)
                end,
            })
            require("jupytext").setup(opts)
        end,
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        ft = { "markdown", "quarto" },
        opts = {
            code = { width = "block", min_width = 80, left_pad = 2, right_pad = 2, border = "thin" },
            heading = { width = "block", left_pad = 1, right_pad = 2 },
            latex = { converter = { "latex2text" } }, -- pylatexenc, in the nvim python venv
            -- course notebooks use raw HTML: hide the tags, style what's inside
            html = {
                tag = {
                    b = { icon = "", scope_highlight = "@markup.strong" },
                    i = { icon = "", scope_highlight = "@markup.italic" },
                    ul = { icon = "" },
                    li = { icon = "● ", highlight = "RenderMarkdownBullet" },
                },
            },
        },
    },
    {
        "quarto-dev/quarto-nvim",
        dependencies = { "jmbuhr/otter.nvim", "nvim-treesitter/nvim-treesitter" },
        ft = { "quarto", "markdown" },
        opts = {
            lspFeatures = {
                enabled = true,
                languages = { "python" },
                chunks = "all",
                diagnostics = { enabled = true }, -- refresh timing: see otter.nvim below
                completion = { enabled = true },
            },
            codeRunner = { enabled = true, default_method = "molten" },
        },
        config = function(_, opts)
            require("quarto").setup(opts)
            -- only notebooks, not every README
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "markdown",
                callback = function(ev)
                    if vim.api.nvim_buf_get_name(ev.buf):match("%.ipynb$") then
                        require("quarto").activate()
                        vim.keymap.set("n", "<leader>f", format_notebook,
                            { buffer = ev.buf, desc = "Notebook: format cells (ruff)" })
                        -- wrap long markdown lines at word boundaries
                        vim.opt_local.linebreak = true
                        vim.opt_local.breakindent = true
                    end
                end,
            })
        end,
        keys = {
            { "<leader>mc", function() require("quarto.runner").run_cell() end, desc = "Notebook: run cell" },
            { "<leader>ma", function() require("quarto.runner").run_above() end, desc = "Notebook: run cell and above" },
            { "<leader>mA", function() require("quarto.runner").run_all() end, desc = "Notebook: run all cells" },
            { "<leader>ml", function() require("quarto.runner").run_line() end, desc = "Notebook: run line" },
            { "<leader>mr", function() require("quarto.runner").run_range() end, mode = "v", desc = "Notebook: run selection" },
        },
    },
    {
        "jmbuhr/otter.nvim",
        opts = {
            lsp = {
                -- default is save-only, so errors from half-typed code (`rever`, an open
                -- bracket) stuck around until :w. quarto's `triggers` option isn't passed on.
                diagnostic_update_events = { "BufWritePost", "InsertLeave", "TextChanged" },
            },
        },
    },
    {
        "benlubas/molten-nvim",
        version = false, -- v1.9.2 crashes on save with nvim 0.12 (remove_comments); fixed on main
        lazy = false,
        build = ":UpdateRemotePlugins",
        init = function()
            vim.g.molten_image_provider = "none" -- plots: use %matplotlib macosx
            vim.g.molten_auto_open_output = false
            vim.g.molten_virt_text_output = true -- output shown under each cell
            vim.g.molten_virt_lines_off_by_1 = true -- below the closing ``` fence
            vim.g.molten_virt_text_max_lines = 20
            vim.g.molten_wrap_output = true
            vim.g.molten_output_win_max_height = 20
            vim.g.molten_output_win_border = "rounded"

            vim.api.nvim_create_autocmd("BufAdd", { pattern = "*.ipynb", callback = init_notebook })
            -- BufAdd doesn't fire for the file passed on the command line
            vim.api.nvim_create_autocmd("BufEnter", {
                pattern = "*.ipynb",
                callback = function(ev)
                    if vim.v.vim_did_enter ~= 1 then init_notebook(ev) end
                end,
            })
            -- keep outputs in the .ipynb on save
            vim.api.nvim_create_autocmd("BufWritePost", {
                pattern = "*.ipynb",
                callback = function()
                    if require("molten.status").initialized() == "Molten" then
                        -- drop molten's "Exporting N cell output(s) to <path>" notice; it's long
                        -- enough to cause a "Press ENTER" prompt on every :w (`silent` doesn't help)
                        local notify = vim.notify
                        vim.notify = function(msg, ...)
                            if not tostring(msg):match("^%[Molten%] Exporting") then
                                notify(msg, ...)
                            end
                        end
                        local ok, err = pcall(vim.cmd, "MoltenExportOutput!")
                        -- molten sends its notice via vim.schedule, so restore after that has run
                        vim.schedule(function() vim.notify = notify end)
                        if not ok then
                            notify("Saving notebook outputs failed: " .. err, vim.log.levels.ERROR)
                        end
                    end
                end,
            })
        end,
        keys = {
            { "<leader>mi", ":MoltenInit ml<CR>", desc = "Molten: start ML kernel" },
            { "<leader>mo", ":noautocmd MoltenEnterOutput<CR>", desc = "Molten: open output window" },
            { "<leader>mh", ":MoltenHideOutput<CR>", desc = "Molten: hide output" },
            { "<leader>md", ":MoltenDelete<CR>", desc = "Molten: delete cell output" },
            { "<leader>mx", ":MoltenInterrupt<CR>", desc = "Molten: interrupt kernel" },
        },
    },
}
