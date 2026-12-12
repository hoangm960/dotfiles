return {
    "williamboman/mason.nvim",
    dependencies = {
        "williamboman/mason-lspconfig.nvim",
        "neovim/nvim-lspconfig",
        "artemave/workspace-diagnostics.nvim",
    },
    opts = {
        servers = {
            ruby_lsp = {},
            html = {
                filetypes = { "html", "templ", "eruby" },
            },
            tailwindcss = {
                filetypes = {
                    "astro",
                    "blade",
                    "css",
                    "eruby",
                    "html",
                    "htmlangular",
                    "htmldjango",
                    "javascript",
                    "javascriptreact",
                    "less",
                    "liquid",
                    "markdown",
                    "php",
                    "sass",
                    "scss",
                    "stylus",
                    "svelte",
                    "templ",
                    "twig",
                    "typescript",
                    "typescriptreact",
                    "vue",
                },
            },
            lua_ls = {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim", "require", "Snacks" },
                        },
                        completion = {
                            callSnippet = "Replace",
                        },
                        workspace = {
                            library = {
                                [vim.fn.expand("$VIMRUNTIME/lua")] = true,
                                [vim.fn.stdpath("config") .. "/lua"] = true,
                            },
                        },
                        telemetry = {
                            enable = false,
                        },
                    },
                },
            },
            vtsls = {
                settings = {
                    typescript = {
                        updateImportsOnFileMove = { enabled = "always" },
                        inlayHints = {
                            parameterNames = { enabled = "literals" },
                            parameterTypes = { enabled = true },
                            variableTypes = { enabled = false },
                            propertyDeclarationTypes = { enabled = true },
                            functionLikeReturnTypes = { enabled = true },
                            enumMemberValues = { enabled = true },
                        },
                    },
                },
                on_attach = function(client, bufnr)
                    vim.defer_fn(function()
                        require("workspace-diagnostics").populate_workspace_diagnostics(client, bufnr)
                    end, 2000)
                end,
                init_options = {
                    preferences = {
                        includeCompletionsWithSnippetText = true,
                        includeCompletionsForImportStatements = true,
                    },
                },
            },
        },
    },

    config = function(_, opts)
        local mason = require("mason")
        local mason_lspconfig = require("mason-lspconfig")

        mason.setup({
            ui = {
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        })

        mason_lspconfig.setup({
            automatic_enable = {
                exclude = { "stylua" },
            },
            ensure_installed = {
                "ruby_lsp",
                "rubocop",
                "lua_ls",
                "vtsls",
                "html",
                "cssls",
                "tailwindcss",
                "emmet_language_server",
                "eslint",
                "ruff",
                "pyright",
            },
        })

        for server, config in pairs(opts.servers) do
            vim.lsp.config(server, config)
            vim.lsp.enable(server)
        end

        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("UserLspConfig", {}),
            callback = function(ev)
                local keyopts = { buffer = ev.buf, silent = true }

                keyopts.desc = "Show LSP references"
                vim.keymap.set("n", "gR", function()
                    Snacks.picker.lsp_references()
                end, keyopts)

                keyopts.desc = "Go to declaration"
                vim.keymap.set("n", "gD", function()
                    Snacks.picker.lsp_declarations()
                end, keyopts)

                keyopts.desc = "Show LSP definitions"
                vim.keymap.set("n", "gd", function()
                    Snacks.picker.lsp_definitions()
                end, keyopts)

                keyopts.desc = "Show LSP implementations"
                vim.keymap.set("n", "gi", function()
                    Snacks.picker.lsp_implementations()
                end, keyopts)

                keyopts.desc = "Show LSP type definitions"
                vim.keymap.set("n", "gt", function()
                    Snacks.picker.lsp_type_definitions()
                end, keyopts)

                keyopts.desc = "See available code actions"
                vim.keymap.set({ "n", "v" }, "<leader>ca", function()
                    vim.lsp.buf.code_action()
                end, keyopts)

                keyopts.desc = "Smart rename"
                vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, keyopts)

                keyopts.desc = "Show line diagnostics"
                vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, keyopts)

                keyopts.desc = "Show documentation for what is under cursor"
                vim.keymap.set("n", "K", vim.lsp.buf.hover, keyopts)

                keyopts.desc = "Restart LSP"
                vim.keymap.set(
                    "n",
                    "<leader>rs",
                    vim.fn.exists(":lsp") == 2 and ":lsp restart<CR>" or ":LspRestart<CR>",
                    keyopts
                )

                vim.keymap.set("i", "<C-h>", function()
                    vim.lsp.buf.signature_help()
                end, keyopts)
            end,
        })

        local signs = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = "󰠠 ",
            [vim.diagnostic.severity.INFO] = " ",
        }

        vim.diagnostic.config({
            signs = {
                text = signs,
            },
            virtual_text = true,
            underline = true,
            update_in_insert = false,
        })
    end,
}
