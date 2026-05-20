local lang_configs = require("core.langs.init")

local file_types = {}
for lang_name, config in pairs(lang_configs) do
	file_types[lang_name] = config.linters
end

-- Custom eslint_d parser to handle missing config file gracefully
require("lint").linters.eslint_d = {
	cmd = "eslint_d",
	stdin = true,
	args = {
		"--format",
		"json",
		"--stdin",
		"--stdin-filename",
		function()
			return vim.api.nvim_buf_get_name(0)
		end,
	},
	stream = "stdout",
	ignore_exitcode = true,
	parser = function(output, bufnr)
		-- Handle error cases where eslint_d can't find config file
		if output == nil or output == "" then
			return {}
		end

		-- Check if output contains error about missing config
		if string.find(output, "Could not find config file") then
			-- Return empty diagnostics instead of trying to parse error message
			return {}
		end

		-- Try to parse JSON output
		local ok, data = pcall(vim.json.decode, output)
		if not ok or not data then
			return {}
		end

		local diagnostics = {}
		if data and type(data) == "table" then
			for _, result in ipairs(data) do
				if result.messages then
					for _, message in ipairs(result.messages) do
						table.insert(diagnostics, {
							source = "eslint_d",
							range = {
								["start"] = {
									line = (message.line or 1) - 1,
									character = (message.column or 1) - 1,
								},
								["end"] = {
									line = (message.endLine or message.line or 1) - 1,
									character = (message.endColumn or message.column or 1) - 1,
								},
							},
							message = message.message or "",
							severity = message.severity == 1
									and vim.diagnostic.severity.WARN
									or vim.diagnostic.severity.ERROR,
							code = message.ruleId,
						})
					end
				end
			end
		end

		return diagnostics
	end,
}

--[[
require("lint").linters.clang_format = {
	cmd = "clang-format",
	stdin = true,
	args = { "--dry-run", "--Werror", "--style=file" },
	stream = "stdout",
	ignore_exitcode = true,
	parser = function(output, _)
		local diagnostics = {}
		print("Clang-format output:", output)
		for _, line in ipairs(vim.split(output, "\n")) do
			local filename, row, col, message = string.match(line, "^(.*):(%d+):(%d+): (.+)$")
			if filename and row and col and message then
				table.insert(diagnostics, {
					source = "clang-format",
					range = {
						["start"] = { line = tonumber(row) - 1, character = tonumber(col) - 1 },
						["end"] = { line = tonumber(row) - 1, character = tonumber(col) },
					},
					message = message,
					severity = vim.diagnostic.severity.WARN,
				})
			end
		end
		return diagnostics
	end,
}
]]

require("lint").linters_by_ft = file_types

vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
	callback = function()
		require("lint").try_lint()
	end,
})
