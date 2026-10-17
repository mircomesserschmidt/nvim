return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "mason-org/mason.nvim",
        "mason-org/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
    },

    config = function()
        local cmp = require('cmp')

        -- Neovim 0.11+ style: vim.lsp.config() instead of require("lspconfig").xyz.setup()
        -- every server gets nvim-cmp's completion capabilities
        vim.lsp.config("*", {
            capabilities = require("cmp_nvim_lsp").default_capabilities(),
        })

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "Lua 5.1" },
                    diagnostics = {
                        globals = { "vim", "it", "describe", "before_each", "after_each" },
                    }
                }
            }
        })

        -- Lombok support for Java (Mason's jdtls package ships lombok.jar)
        vim.env.JDTLS_JVM_ARGS = "-javaagent:" .. vim.fn.stdpath("data") .. "/mason/share/jdtls/lombok.jar"

        require("fidget").setup({})
        require("mason").setup()
        require("mason-lspconfig").setup({
            -- installed by Mason and started automatically
            ensure_installed = {
                "lua_ls",
                "rust_analyzer", -- Rust
                "clangd",        -- C / C++
                "jdtls",         -- Java (runs on JDK 21+)
                "ts_ls",         -- JavaScript / TypeScript
                "gopls",         -- Go (needs `go` installed)
                "pylsp",         -- Python
            },
        })

        -- LSP keymaps. Built in since Neovim 0.11: K hover, grn rename, gra code action,
        -- grr references, gri implementation, gO symbols, [d ]d diagnostics, <C-s> signature help
        vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(ev)
                vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
                vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, { buffer = ev.buf, desc = "Format file" })
            end,
        })

        local cmp_select = { behavior = cmp.SelectBehavior.Select }

        cmp.setup({
            snippet = {
                expand = function(args)
                    require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ['<C-p>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-n>'] = cmp.mapping.select_next_item(cmp_select),
                ['<C-i>'] = cmp.mapping.confirm({ select = true }),
                ["<C-Space>"] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = 'nvim_lsp' },
                { name = 'luasnip' }, -- For luasnip users.
                { name = 'path' },
            }, {
                    { name = 'buffer' },
                })
        })

        vim.diagnostic.config({
            virtual_text = true, -- show errors next to the line (off by default since Neovim 0.11)
            -- update_in_insert = true,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = true,
                header = "",
                prefix = "",
            },
        })
    end
}
