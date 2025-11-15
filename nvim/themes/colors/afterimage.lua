-- Based on the bundled Ghostty theme.
vim.o.background = "light"
vim.o.termguicolors = true
vim.cmd.highlight("clear")
vim.g.colors_name = "afterimage"

local highlights = {
  Normal = { fg = "#211522", bg = "#fff7fb" },
  NormalFloat = { fg = "#211522", bg = "#f6ecf2" },
  FloatBorder = { fg = "#786676", bg = "#f6ecf2" },
  WinSeparator = { fg = "#d9c9d4" },
  Cursor = { fg = "#fff7fb", bg = "#6f356e" },
  CursorLine = { bg = "#f6ecf2" },
  CursorLineNr = { fg = "#211522", bold = true },
  LineNr = { fg = "#786676" },
  SignColumn = { bg = "#fff7fb" },
  StatusLine = { fg = "#211522", bg = "#ecdde6" },
  StatusLineNC = { fg = "#786676", bg = "#f6ecf2" },
  Pmenu = { fg = "#211522", bg = "#f6ecf2" },
  PmenuSel = { fg = "#211522", bg = "#ecdde6", bold = true },
  Visual = { bg = "#ecdde6" },
  Search = { fg = "#211522", bg = "#efe7cf" },
  IncSearch = { fg = "#fff7fb", bg = "#143b77", bold = true },
  MatchParen = { fg = "#1a478e", bg = "#ecdde6", bold = true },
  Directory = { fg = "#1a478e" },
  Comment = { fg = "#786676", italic = true },
  String = { fg = "#175b36" },
  Constant = { fg = "#695000" },
  Number = { fg = "#695000" },
  Identifier = { fg = "#211522" },
  Function = { fg = "#1a478e" },
  Statement = { fg = "#623080", bold = true },
  Operator = { fg = "#6f356e" },
  Type = { fg = "#005765" },
  PreProc = { fg = "#623080" },
  Special = { fg = "#005765" },
  Error = { fg = "#881f3b", bold = true },
  Todo = { fg = "#695000", bold = true },
  DiagnosticError = { fg = "#881f3b" },
  DiagnosticWarn = { fg = "#695000" },
  DiagnosticInfo = { fg = "#1a478e" },
  DiagnosticHint = { fg = "#005765" },
  DiagnosticOk = { fg = "#175b36" },
  DiffAdd = { bg = "#dcefe2" },
  DiffChange = { bg = "#f6ecf2" },
  DiffDelete = { fg = "#881f3b", bg = "#f9dde5" },
  DiffText = { bg = "#efe7cf" },
  Added = { fg = "#175b36" },
  Changed = { fg = "#695000" },
  Removed = { fg = "#881f3b" },
  ["@function.builtin"] = { fg = "#143b77" },
  ["@variable.builtin"] = { fg = "#143b77" },
  Keyword = { link = "Statement" },
  Float = { link = "Number" },
  Boolean = { link = "Constant" },
  ["@lsp.type.function"] = { link = "Function" },
  ["@lsp.type.method"] = { link = "Function" },
  ["@lsp.type.type"] = { link = "Type" },
}

for group, attributes in pairs(highlights) do
  vim.api.nvim_set_hl(0, group, attributes)
end
