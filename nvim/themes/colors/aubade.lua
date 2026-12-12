-- Based on the bundled Ghostty theme.
vim.o.background = "light"
vim.o.termguicolors = true
vim.cmd.highlight("clear")
vim.g.colors_name = "aubade"

local highlights = {
  Normal = { fg = "#3a3340", bg = "#fbf6fb" },
  NormalFloat = { fg = "#3a3340", bg = "#f3edf5" },
  FloatBorder = { fg = "#6f637a", bg = "#f3edf5" },
  WinSeparator = { fg = "#d9cfe0" },
  Cursor = { fg = "#fbf6fb", bg = "#ae3f84" },
  CursorLine = { bg = "#f3edf5" },
  CursorLineNr = { fg = "#3a3340", bold = true },
  LineNr = { fg = "#6f637a" },
  SignColumn = { bg = "#fbf6fb" },
  StatusLine = { fg = "#3a3340", bg = "#ebe2ee" },
  StatusLineNC = { fg = "#6f637a", bg = "#f3edf5" },
  Pmenu = { fg = "#3a3340", bg = "#f3edf5" },
  PmenuSel = { fg = "#3a3340", bg = "#ebe2ee", bold = true },
  Visual = { bg = "#ebe2ee" },
  Search = { fg = "#3a3340", bg = "#f2e8cf" },
  IncSearch = { fg = "#fbf6fb", bg = "#3d329e", bold = true },
  MatchParen = { fg = "#4a3cc0", bg = "#ebe2ee", bold = true },
  Directory = { fg = "#4a3cc0" },
  Comment = { fg = "#6f637a", italic = true },
  String = { fg = "#2e7d6e" },
  Constant = { fg = "#8c610c" },
  Number = { fg = "#8c610c" },
  Identifier = { fg = "#3a3340" },
  Function = { fg = "#4a3cc0" },
  Statement = { fg = "#8a4bc0", bold = true },
  Operator = { fg = "#ae3f84" },
  Type = { fg = "#ae3f84" },
  PreProc = { fg = "#8a4bc0" },
  Special = { fg = "#ae3f84" },
  Error = { fg = "#c0303a", bold = true },
  Todo = { fg = "#8c610c", bold = true },
  DiagnosticError = { fg = "#c0303a" },
  DiagnosticWarn = { fg = "#8c610c" },
  DiagnosticInfo = { fg = "#4a3cc0" },
  DiagnosticHint = { fg = "#ae3f84" },
  DiagnosticOk = { fg = "#2e7d6e" },
  DiffAdd = { bg = "#e0eee9" },
  DiffChange = { bg = "#f3edf5" },
  DiffDelete = { fg = "#c0303a", bg = "#f6dfe4" },
  DiffText = { bg = "#f2e8cf" },
  Added = { fg = "#2e7d6e" },
  Changed = { fg = "#8c610c" },
  Removed = { fg = "#c0303a" },
  ["@function.builtin"] = { fg = "#3d329e" },
  ["@variable.builtin"] = { fg = "#3d329e" },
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
