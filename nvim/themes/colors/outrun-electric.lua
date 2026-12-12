vim.o.background = "dark"
vim.o.termguicolors = true
vim.cmd.highlight("clear")
vim.g.colors_name = "outrun-electric"

local bg, fg = "#0c0a20", "#f2f3f7"
local alternate, selection, border = "#090819", "#1f1147", "#3b4167"
local comment, string_color = "#546a90", "#7984d1"
local blue, cyan, magenta, violet = "#1ea8fc", "#42c6ff", "#ff2afc", "#df85ff"
local green, yellow, red = "#a7da1e", "#ffd400", "#e61f44"

local highlights = {
  Normal = { fg = fg, bg = bg },
  NormalFloat = { fg = fg, bg = alternate },
  FloatBorder = { fg = border, bg = alternate },
  WinSeparator = { fg = border },
  Cursor = { fg = bg, bg = magenta },
  CursorLine = { bg = "#110d26" },
  CursorLineNr = { fg = fg, bold = true },
  LineNr = { fg = comment },
  SignColumn = { bg = bg },
  StatusLine = { fg = fg, bg = selection },
  StatusLineNC = { fg = string_color, bg = alternate },
  Pmenu = { fg = fg, bg = alternate },
  PmenuSel = { fg = fg, bg = selection, bold = true },
  Visual = { bg = selection },
  Search = { fg = bg, bg = yellow },
  IncSearch = { fg = bg, bg = cyan },
  MatchParen = { fg = cyan, bg = selection, bold = true },
  Directory = { fg = blue },
  NonText = { fg = comment },
  Comment = { fg = comment, italic = true },
  String = { fg = string_color },
  Constant = { fg = violet },
  Number = { fg = yellow },
  Identifier = { fg = violet },
  Function = { fg = cyan },
  Statement = { fg = magenta, bold = true },
  Operator = { fg = magenta },
  Type = { fg = yellow },
  PreProc = { fg = blue },
  Special = { fg = "#a875ff" },
  Error = { fg = red, bold = true },
  Todo = { fg = yellow, bold = true },
  DiagnosticError = { fg = red },
  DiagnosticWarn = { fg = yellow },
  DiagnosticInfo = { fg = blue },
  DiagnosticHint = { fg = cyan },
  DiagnosticOk = { fg = green },
  DiffAdd = { bg = "#1d231b" },
  DiffChange = { bg = "#131033" },
  DiffDelete = { fg = red, bg = "#281025" },
  DiffText = { bg = "#293459" },
  Added = { fg = green },
  Changed = { fg = blue },
  Removed = { fg = red },
}

local links = {
  Boolean = "Constant",
  Character = "String",
  Float = "Number",
  Keyword = "Statement",
  ["@variable"] = "Identifier",
  ["@variable.builtin"] = "PreProc",
  ["@function.builtin"] = "PreProc",
  ["@module.builtin"] = "PreProc",
  ["@comment.documentation"] = "Special",
  ["@lsp.type.function"] = "Function",
  ["@lsp.type.method"] = "Function",
  ["@lsp.type.parameter"] = "Identifier",
  ["@lsp.type.variable"] = "Identifier",
  ["@lsp.type.type"] = "Type",
}

for group, attributes in pairs(highlights) do
  vim.api.nvim_set_hl(0, group, attributes)
end
for group, target in pairs(links) do
  vim.api.nvim_set_hl(0, group, { link = target })
end
