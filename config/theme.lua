local p = dofile(vim.fn.expand("~/unix-toolkit-tools/nvim-setup/config/palette.lua"))
vim.opt.termguicolors = true
vim.cmd("colorscheme default")
local groups = {
  Normal = { fg = p.foreground, bg = p.background },
  Comment = { fg = p.muted, italic = true },
  Keyword = { fg = p.pink }, Statement = { fg = p.pink },
  Function = { fg = p.blue }, Type = { fg = p.orange },
  String = { fg = p.orange }, Number = { fg = p.red },
  Identifier = { fg = p.cyan }, Title = { fg = p.pink, bold = true },
  Visual = { bg = p.selection }, CursorLine = { bg = "#24182f" },
  LineNr = { fg = p.muted }, CursorLineNr = { fg = p.orange, bold = true },
  Pmenu = { fg = p.foreground, bg = "#24182f" },
  PmenuSel = { fg = p.background, bg = p.pink },
  DiagnosticError = { fg = p.red }, DiagnosticWarn = { fg = p.orange },
  DiagnosticInfo = { fg = p.blue }, DiagnosticHint = { fg = p.cyan },
}
for name, value in pairs(groups) do vim.api.nvim_set_hl(0, name, value) end
vim.g.colors_name = "vaporwave"
