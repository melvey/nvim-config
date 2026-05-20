local lang_configs = require("core.langs.init")
local registry = require("mason-registry")

require("mason").setup({
    ui = {
        border = "rounded",
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
        },
    },
    log_level = vim.log.levels.WARN,
})

require("mason-lspconfig").setup({
    automatic_installation = true,
})

local function add_if_mason_package(ret, name)
    local ok = pcall(registry.get_package, name)
    if ok then
        table.insert(ret, name)
    end
end

local function get_used_tools_for_mason()
    local ret = {}

    for _, config in pairs(lang_configs) do
        for _, x in ipairs(config.linters or {}) do
            add_if_mason_package(ret, x)
        end

        for _, x in ipairs(config.formatters or {}) do
            add_if_mason_package(ret, x)
        end

        for _, x in ipairs(config.lsp_servers or {}) do
            add_if_mason_package(ret, x.lsp_name)
        end

        if config.extra_mason ~= nil then
            for _, x in ipairs(config.extra_mason) do
                add_if_mason_package(ret, x.lsp_name or x)
            end
        end
    end

    return ret
end

require("mason-tool-installer").setup({
    ensure_installed = get_used_tools_for_mason(),
    auto_update = true,
})
