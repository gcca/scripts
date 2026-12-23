-- Run with nvim --headless -i NONE -n -c 'luafile tests/themes.lua' -c 'qa!'
local function check()
    local function hl(name)
        return vim.api.nvim_get_hl(0, { name = name, link = false })
    end
    local modes = {}
    for line in io.lines("theme-templates/presets.tsv") do
        local fields = vim.split(line, "\t")
        modes[fields[1]] = fields[2]
    end
    for line in io.lines("theme-colors.txt") do
        if not line:match("^#") then
            local row = vim.split(line, " ")
            vim.cmd.colorscheme(row[3])
            if modes[row[1]] then
                assert(vim.o.background == modes[row[1]], row[1])
                assert(hl("LineNr").fg == tonumber(row[6], 16), row[1])
            end
            vim.cmd.vsplit()
            vim.wait(10)
            vim.cmd.TransparentMode()
            assert(not hl("Normal").bg, row[1])
            for group, field in pairs({ Visual = 7, Search = 9, CurSearch = 8, PmenuSel = 7, DiffText = 8 }) do
                local style = hl(group)
                assert(style.bg == tonumber(row[field], 16) and style.fg == tonumber(row[4], 16),
                       row[1] .. " " .. group .. vim.inspect(style))
            end
            assert(hl("Number").fg == tonumber(row[10], 16), row[1])
            if row[1]:match("^selenized%-") or row[1]:match("^modus%-") then
                assert(hl("GitSignsAdd").fg == tonumber(row[11], 16), row[1])
                assert(hl("GitSignsDelete").fg == tonumber(row[12], 16), row[1])
                assert(hl("DiagnosticError").fg == tonumber(row[13] or row[12], 16), row[1])
            end
            assert(hl("LineNr").fg, row[1])
            if row[1] == "afterimage" then
                for _, name in ipairs({ "Comment", "NonText", "WinSeparator", "StatusLineNC" }) do
                    assert(hl(name).fg == 0x796f78, name)
                end
                assert(hl("String").fg == 0x175b36)
                assert(hl("DiffAdd").fg == 0x175b36 and hl("DiffAdd").bg == 0xdcefe2)
                assert(hl("DiffDelete").fg == 0x881f3b and hl("DiffDelete").bg == 0xf9dde5)
                assert(hl("DiffChange").fg == 0x695000 and hl("DiffChange").bg == 0xefe7cf)
            end
            vim.cmd.close()
        end
    end
    vim.cmd.colorscheme("rose-pine-dawn")
    assert(vim.o.background == "light")
    assert(hl("String").fg == 0x905809 and hl("LineNr").fg == 0x6e6986)
    vim.cmd.colorscheme("rose-pine-main")
    assert(vim.o.background == "dark")
    assert(hl("Visual").bg == 0x9ccfd8 and hl("Normal").fg == 0xe0def4)
    vim.cmd.colorscheme("gruvbox-light")
    assert(vim.o.background == "light")
    vim.cmd.colorscheme("gruvbox")
    assert(vim.o.background == "dark")
    vim.cmd.colorscheme("solarized-light")
    vim.cmd.colorscheme("gruvbox")
    assert(vim.o.background == "dark")
end
local ok, err = pcall(check)
if not ok then
    print(err)
    vim.cmd.cquit()
end
