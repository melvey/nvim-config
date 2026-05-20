vim.api.nvim_create_user_command("FixTripleQuotes", function(opts)
  local line1 = opts.range == 0 and 1 or opts.line1
  local line2 = opts.range == 0 and vim.fn.line("$") or opts.line2

  local cmd = string.format(
    [[%d,%ds/"""\(\_.\{-}\)"""/\=json_encode(submatch(1))/g]],
    line1,
    line2
  )

  local ok, err = pcall(vim.cmd, cmd)
  if not ok then
    vim.notify("FixTripleQuotes failed:\n" .. err, vim.log.levels.ERROR)
  end
end, { range = true, desc = "Fix OpenSearch triple-quoted strings" })
