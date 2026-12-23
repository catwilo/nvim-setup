local enabled = true
vim.api.nvim_create_user_command("MarkdownFormat", function(args)
  if args.args == "off" then enabled = false
  elseif args.args == "on" then enabled = true
  elseif args.args ~= "" then error("Use :MarkdownFormat on|off") end
  vim.notify("Markdown format: " .. (enabled and "on" or "off"))
end, { nargs = "?", complete = function() return { "on", "off" } end })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("MarkdownFormat", { clear = true }),
  callback = function(event)
    if not enabled or vim.bo[event.buf].filetype ~= "markdown" then return end
    local result = vim.system({ vim.fn.expand("~/.local/bin/prettier"),
      "--parser", "markdown", "--prose-wrap", "preserve",
      "--no-config", "--no-editorconfig" },
      { stdin = table.concat(vim.api.nvim_buf_get_lines(event.buf, 0, -1, false), "\n") .. "\n",
        text = true }):wait(5000)
    if result.code ~= 0 then error("Markdown formatting failed: " .. (result.stderr or "")) end
    local view = vim.fn.winsaveview()
    local lines = vim.split(result.stdout:gsub("\n$", ""), "\n", { plain = true })
    vim.api.nvim_buf_set_lines(event.buf, 0, -1, false, lines)
    vim.fn.winrestview(view)
  end,
})
