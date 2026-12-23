local palettes = {}
for line in io.lines(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2)) .. "/../../../theme-colors.txt") do
    if not line:match("^#") then
        local fields = vim.split(line, " ")
        local scheme = fields[3]
        -- Both Solarized dark presets use the same editor scheme and background.
        palettes[scheme] = palettes[scheme] or vim.tbl_map(function(rgb)
            return "#" .. rgb
        end, vim.list_slice(fields, 4))
    end
end

local function load(scheme, mode)
    local bg, fg, muted, selection, current, other, number, added, removed, err = unpack(palettes[scheme])
    vim.o.termguicolors = true
    vim.o.background = mode
    vim.cmd.highlight("clear")
    vim.g.colors_name = scheme
    local function paint(names, style)
        for name in names:gmatch("%S+") do vim.api.nvim_set_hl(0, name, style) end
    end
    paint("Normal NormalFloat Pmenu", { fg = fg, bg = bg })
    paint("FloatBorder WinSeparator LineNr Comment NonText", { fg = muted })
    paint("Cursor", { fg = bg, bg = fg })
    paint("CursorLineNr Todo", { fg = current, bold = true })
    paint("Visual PmenuSel", { fg = bg, bg = selection })
    paint("Search", { fg = bg, bg = other })
    paint("CurSearch IncSearch MatchParen", { fg = bg, bg = current, bold = true })
    paint("Directory Function DiagnosticInfo @function.builtin", { fg = selection })
    paint("String Character DiagnosticOk Added", { fg = added })
    paint("Constant Number Float Boolean", { fg = number })
    local warning = scheme:match("^gcca%-modus%-") and current or number
    paint("DiagnosticWarn", { fg = warning })
    paint("Identifier Operator Delimiter @variable", { fg = fg })
    paint("Keyword Statement PreProc", { fg = other, bold = true })
    paint("Type Special DiagnosticHint", { fg = other })
    paint("DiagnosticError Error", { fg = err or removed })
    paint("Removed", { fg = removed })
    paint("DiffAdd", { fg = added, underline = true })
    paint("DiffDelete", { fg = removed, underline = true })
    paint("DiffChange", { fg = other, underline = true })
    paint("DiffText", { fg = bg, bg = current, bold = true })
end

return { palettes = palettes, load = load }
