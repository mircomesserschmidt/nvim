-- nvim-treesitter `main` branch (the old `master` branch doesn't support Neovim 0.12).
-- Needs the tree-sitter CLI: brew install tree-sitter-cli
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        -- installs missing parsers in the background, no-op when already installed
        require("nvim-treesitter").install({
            "c", "lua", "vim", "vimdoc", "query", "javascript", "typescript", "tsx",
            "rust", "jsdoc", "bash", "java", "python", "go", "gomod", "markdown", "markdown_inline",
            "html", "latex", "yaml", -- render-markdown: HTML tags/comments, $math$ in notebooks
        })

        -- highlighting + indentation for every filetype that has a parser
        vim.api.nvim_create_autocmd("FileType", {
            callback = function(ev)
                if pcall(vim.treesitter.start, ev.buf) then
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end
}
