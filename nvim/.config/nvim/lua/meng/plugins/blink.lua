return {
    "saghen/blink.cmp",
    dependencies = { "rafamadriz/friendly-snippets" },
    version = "1.*",

    opts = {
        keymap = {
            preset = "default",

            ["<C-k>"] = { "select_prev", "fallback" },
            ["<C-j>"] = { "select_next", "fallback" },
            ["<C-leader>"] = { "show" },
            ["<C-l>"] = { "select_and_accept" },
        },

        appearance = {
            nerd_font_variant = "normal",
        },
        signature = { enabled = true },
        completion = {
            ghost_text = { enabled = true },
            documentation = { auto_show = true },
        },
        fuzzy = {
            sorts = {
                function(a, b)
                    local priority = { lsp = 1, snippets = 2, path = 3, buffer = 4 }
                    local pa = priority[a.source_id] or 99
                    local pb = priority[b.source_id] or 99
                    if pa ~= pb then return pa < pb end
                end,
                "score",
                "sort_text",
            },
        },
        sources = {
            default = { "lsp", "snippets", "path", "buffer" },
            providers = {
                lsp = {
                    fallbacks = {},
                    score_offset = 10,
                },
                path = {
                    fallbacks = {},
                    score_offset = -3,
                },
                buffer = {
                    score_offset = -6,
                    opts = {
                        get_bufnrs = function()
                            return vim.tbl_filter(function(bufnr)
                                return vim.bo[bufnr].buftype == "" and vim.bo[bufnr].buflisted
                            end, vim.api.nvim_list_bufs())
                        end,
                    },
                },
                snippets = {
                    opts = {
                        extended_filetypes = {
                            ruby = { "rails", "rspec", "rdoc" },
                            eruby = { "html", "rails" },
                        },
                    },
                },
            },
        },
    },
    opts_extend = { "sources.default" },
}
