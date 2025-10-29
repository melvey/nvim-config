---@type LanguageDefinition
local M = {
    lang_name = "typescriptreact",

    formatter_lang_name = "typescript", -- Use TypeScript formatters
    treesitter_lang_name = "tsx", -- Treesitter uses "tsx" not "typescriptreact"

    formatters = { "prettier" },

    linters = {
        "eslint_d",
    },

    lsp_servers = {
        {
            lsp_name = "ts_ls",
            lsp_settings = {}, -- Will inherit from typescript config
        },
    },

    mason_skip_linters = true, -- Already installed via typescript
    mason_skip_formatters = true, -- Already installed via typescript
}

return M
