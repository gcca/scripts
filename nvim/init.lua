vim.loader.enable()

--: {{{ Plugins
vim.pack.add({
    "https://github.com/folke/snacks.nvim",
    "https://github.com/folke/which-key.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
})
--: }}} Plugins

--: {{{ Themes
local init_path = vim.uv.fs_realpath(debug.getinfo(1, "S").source:sub(2))
vim.opt.runtimepath:prepend(vim.fs.dirname(init_path) .. "/themes")
-- Colorschemes selected by `gcca-theme choose`; loaded lazily by :colorscheme.
vim.pack.add({
    "https://github.com/bytebeast/winteriscoming.nvim",
    "https://github.com/folke/tokyonight.nvim",
    { src = "https://github.com/catppuccin/nvim",  name = "catppuccin" },
    "https://github.com/ellisonleao/gruvbox.nvim",
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
    "https://github.com/Mofiqul/dracula.nvim",
    "https://github.com/maxmx03/solarized.nvim",
})
--: }}} Themes

--: {{{ AutoCmd

vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function()
        if vim.bo.filetype == "" and vim.fn.expand("%") ~= "" then
            vim.cmd("filetype detect")
        end
    end,
})
--: }}} AutoCmd

--: {{{ Custom commands
vim.api.nvim_create_user_command('DarkMode', function()
    vim.cmd [[hi Normal guibg=black]]
    vim.cmd [[hi NormalNC guibg=black]]
    vim.cmd [[hi SignColumn guibg=black]]
    vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#070707' })
    vim.api.nvim_set_hl(0, 'VertSplit', { fg = 'black', bg = 'black' })
    vim.cmd [[hi NeotreeNormal guibg=black]]
    vim.api.nvim_set_hl(0, 'NeotreeEndOfBuffer', { bg = 'black', fg = 'black' })
end, {})

local palettes = require("gcca").palettes

local function clear_backgrounds()
    -- UI overlays, selections and diff hunks must keep their own backgrounds.
    for _, name in ipairs({ "Normal", "NormalNC", "SignColumn", "FoldColumn", "EndOfBuffer", "LineNr" }) do
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        hl.bg, hl.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, name, hl)
    end
end

local function apply_contrast(event)
    clear_backgrounds()
    local colors = palettes[event and event.match or ""] or palettes[vim.g.colors_name]
    if not colors then return end
    local bg, fg, muted, selection, current, other, number, added, removed = unpack(colors)
    local function paint(names, style)
        for name in names:gmatch("%S+") do vim.api.nvim_set_hl(0, name, style) end
    end
    if event.match == "solarized-light" then paint("Normal", { fg = fg }) end
    if event.match == "catppuccin-latte" or event.match == "tokyonight-day"
        or event.match == "gruvbox-light" then
        paint("String @string", { fg = added })
        paint("Type @type Keyword @keyword", { fg = other })
        paint("Function @function @function.call", { fg = selection })
        paint("Constant Boolean @constant", { fg = number })
    elseif event.match == "rose-pine-moon" then
        paint("Keyword @keyword", { fg = other })
    end
    paint("LineNr LineNrAbove LineNrBelow Comment StatusLineNC", { fg = muted })
    paint("CursorLineNr", { fg = current, bold = true })
    paint("StatusLine", { fg = fg, bold = true })
    paint("Number Float @number @number.float", { fg = number })
    paint("Visual VisualNOS PmenuSel SnacksPickerListCursorLine", { fg = bg, bg = selection })
    paint("Search SnacksPickerMatch", { fg = bg, bg = other })
    paint("CurSearch IncSearch MatchParen", { fg = bg, bg = current, bold = true })
    paint("Added GitSignsAdd", { fg = added })
    paint("Removed GitSignsDelete", { fg = removed })
    -- Retain theme hunk backgrounds, including reverse-video styles.
    for name, accent in pairs({ DiffAdd = added, DiffDelete = removed, DiffChange = other }) do
        local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
        if not hl.bg and not hl.reverse then
            paint(name, { fg = accent, underline = true })
        end
    end
    paint("DiffText", { fg = bg, bg = current, bold = true })
end

vim.api.nvim_create_autocmd("ColorSchemePre", {
    callback = function(event)
        if event.match == "rose-pine-dawn" then
            local _, fg, muted, pine, gold, iris, _, foam, love = unpack(palettes[event.match])
            require("rose-pine").setup({ palette = { dawn = {
                text = fg, muted = muted, subtle = muted, pine = pine, gold = gold,
                iris = iris, foam = foam, leaf = foam, love = love, rose = "#964c4a",
            } } })
        elseif event.match == "gruvbox" then
            vim.o.background = "dark"
        end
    end,
})
vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_contrast })
vim.api.nvim_create_user_command('TransparentMode', clear_backgrounds, {})

vim.api.nvim_create_user_command('ShowCursorLine', function()
    vim.cmd [[
        hi! link CursorLineSign CursorLine
        set cursorline
    ]]
end, {})

vim.api.nvim_create_user_command('ReplaceUUIDs', function()
    local pattern = [[\v<\x{8}-\x{4}-\x{4}-\x{4}-\x{12}>]]
    local line = vim.api.nvim_get_current_line()
    local failure
    local updated = vim.fn.substitute(line, pattern, function()
        local result = vim.system({ "uuidgen" }, { text = true }):wait()
        if result.code ~= 0 then
            failure = "uuidgen failed"
            return ""
        end
        return vim.trim(result.stdout):lower()
    end, "g")
    if failure then
        vim.notify(failure, vim.log.levels.ERROR)
    elseif updated ~= line then
        vim.api.nvim_set_current_line(updated)
    end
end, {})

vim.api.nvim_create_user_command('GenNM', function(opts)
    local args = opts.fargs
    if #args > 2 then
        return vim.notify("GenNM espera uno o dos enteros.", vim.log.levels.ERROR)
    end
    local bounds = {}
    for i, arg in ipairs(args) do
        local n = tonumber(arg)
        if not arg:match("^[+-]?%d+$") or not n or math.abs(n) > 2^53 - 1 then
            return vim.notify("GenNM espera un entero válido: " .. arg, vim.log.levels.ERROR)
        end
        bounds[i] = n
    end
    local first, last = 0, bounds[1]
    if bounds[2] then first, last = bounds[1], bounds[2] end
    if first > last then
        return vim.notify("GenNM espera un rango ascendente.", vim.log.levels.ERROR)
    end
    local lines = {}
    for n = first, last do lines[#lines + 1] = string.format("%.0f,", n) end
    vim.api.nvim_put(lines, "l", true, true)
end, { nargs = '+' })

vim.api.nvim_create_user_command('RBClip', function()
    vim.api.nvim_command('%d')
    vim.api.nvim_command('normal! "+p')
end, {})
vim.keymap.set('n', '<leader>kw', ':RBClip<CR>', { noremap = true, silent = true })
--: }}} Custom commands

--: {{{ Diagnostic signs

vim.diagnostic.config({
    virtual_text = {
        prefix = function(diag)
            if diag.severity == vim.diagnostic.severity.ERROR then
                return "●"
            elseif diag.severity == vim.diagnostic.severity.WARN then
                return "▲"
            elseif diag.severity == vim.diagnostic.severity.INFO then
                return "■"
            else
                return "➤"
            end
        end,
        spacing = 3,
        source = "if_many",
        severity = nil,
    },
    underline = false,
    update_in_insert = false,
    severity_sort = true,
    float = {
        source = "always",
        border = "rounded",
    },
    signs = false,
})

--: }}} Diagnostic signs

--: {{{ LSP configs
vim.lsp.config("lua_ls", {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    settings = {
        Lua = {
            diagnostics = { globals = { "vim", "NONE", "Snacks" } },
            format = { enable = true },
        },
    },
})

vim.lsp.config("pyright", {
    cmd = { "pyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "pyrightconfig.json" },
    settings = {
        python = {
            analysis = {
                typeCheckingMode = "standard",
            },
        },
    },
})

vim.lsp.config("clangd", {
    cmd = { "clangd", "--background-index", "--clang-tidy" },
    filetypes = { "c", "cpp", "objc", "objcpp", "h", "hpp" },
    root_dir = function(bufnr, on_dir)
        for dir in vim.fs.parents(vim.api.nvim_buf_get_name(bufnr)) do
            if vim.fn.filereadable(dir .. "/compile_commands.json") == 1
                or vim.fn.filereadable(dir .. "/build/compile_commands.json") == 1 then
                return on_dir(dir)
            end
        end
        on_dir(vim.fs.root(bufnr, { "CMakeLists.txt", ".git" }))
    end,
    init_options = {
        fallbackFlags = { "-std=c++23" },
    },
})

vim.lsp.config("sourcekit", {
    cmd = { "sourcekit-lsp" },
    filetypes = { "swift" },
    root_markers = { "Package.swift", ".git" },
})

vim.lsp.config("jsonls", {
    cmd = { "vscode-json-language-server", "--stdio" },
    filetypes = { "json", "jsonc" },
    settings = {
        json = {
            validate = { enable = true },
            format = { enable = true },
        },
    },
})

vim.lsp.config("taplo", {
    cmd = { "taplo", "lsp", "stdio" },
    filetypes = { "toml" },
    root_markers = { "Cargo.toml", ".git" },
})

vim.lsp.config("fish_lsp", {
    cmd = { "fish-lsp", "start" },
    filetypes = { "fish" },
    root_markers = { ".git" },
})

vim.lsp.config("html", {
    cmd = { "vscode-html-language-server", "--stdio" },
    filetypes = { "html" },
    root_markers = { ".git" },
    init_options = {
        provideFormatter = true,
    },
})

vim.lsp.config("cssls", {
    cmd = { "vscode-css-language-server", "--stdio" },
    filetypes = { "css", "scss", "less" },
    root_markers = { ".git" },
    settings = {
        css = { validate = true },
        scss = { validate = true },
        less = { validate = true },
    },
})

vim.lsp.config("emmet_language_server", {
    cmd = { "emmet-language-server", "--stdio" },
    filetypes = { "html", "css", "scss", "javascript", "javascriptreact", "typescript", "typescriptreact" },
    root_markers = { ".git" },
})

vim.lsp.config("gopls", {
    cmd = { "gopls" },
    filetypes = { "go", "gomod" },
    root_markers = { "go.work", "go.mod", ".git" },
    settings = {
        gopls = {
            analyses = {
                unusedparams = true,
            },
            staticcheck = true,
        },
    },
})

vim.lsp.config("eslint", {
    cmd = { "vscode-eslint-language-server", "--stdio" },
    filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
    root_markers = { ".eslintrc", ".eslintrc.js", ".eslintrc.json", ".eslintrc.cjs", "eslint.config.js", ".git" },
    settings = {
        validate = "on",
        format = true,
        workingDirectory = { mode = "location" },
    },
})

vim.lsp.config("yamlls", {
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = { "yaml" },
    root_markers = { ".git" },
    settings = {
        yaml = {
            validate = true,
            schemaStore = { enable = true, url = "" },
        },
    },
})

vim.lsp.config('cmake', {
    cmd = { "cmake-language-server" },
    filetypes = { "cmake" },
})

vim.lsp.config("zls", {
    cmd = { "zls" },
    filetypes = { "zig", "zir" },
    root_markers = { "zls.json", "build.zig", ".git" },
    settings = {
        zls = {
            zig_exe_path = "/opt/homebrew/bin/zig",
            enable_inlay_hints = true,
            warn_style = true,
        },
    },
})

for _, name in ipairs({
    "lua_ls", "pyright", "clangd", "sourcekit", "jsonls", "taplo",
    "html", "cssls", "emmet_language_server", "gopls", "eslint", "yamlls",
    "fish_lsp", "cmake", "zls",
}) do
    local cmd = vim.lsp.config[name].cmd
    if vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(name)
    end
end

vim.api.nvim_create_user_command("GccaFormat", function()
    vim.lsp.buf.format({ bufnr = 0, async = false })
end, { desc = "Format current buffer with LSP" })
vim.keymap.set("n", "<leader>fm", "<cmd>GccaFormat<CR>", { desc = "Format code" })

local clangd_idle_timers = {}
vim.api.nvim_create_autocmd("LspDetach", {
    callback = function(args)
        local id = args.data.client_id
        local client = vim.lsp.get_client_by_id(id)
        if not client or client.name ~= "clangd" then return end
        -- LspDetach fires before Neovim removes the buffer from attached_buffers.
        vim.schedule(function()
            if client:is_stopped() or next(client.attached_buffers) or clangd_idle_timers[id] then return end
            local timer
            timer = vim.defer_fn(function()
                if clangd_idle_timers[id] ~= timer then return end
                clangd_idle_timers[id] = nil
                if not client:is_stopped() and not next(client.attached_buffers) then client:stop() end
            end, 5 * 60 * 1000)
            clangd_idle_timers[id] = timer
        end)
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "clangd" then
            local timer = clangd_idle_timers[client.id]
            if timer then
                timer:close()
                clangd_idle_timers[client.id] = nil
            end
            vim.keymap.set("n", "<leader>hx", function()
                local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
                client:request("textDocument/symbolInfo", params, function(err, result)
                    if err then return vim.notify(err.message, vim.log.levels.ERROR) end
                    local symbol = type(result) == "table" and (result[1] or result)
                    if type(symbol) ~= "table" or type(symbol.name) ~= "string" then return vim.notify("No symbol at cursor") end
                    local scope = type(symbol.containerName) == "string" and symbol.containerName:gsub("::$", "") or ""
                    vim.notify(scope == "" and symbol.name or scope .. "::" .. symbol.name)
                end, args.buf)
            end, { buffer = args.buf, desc = "Clangd symbol info" })
            vim.keymap.set("n", "<leader>hh", function()
                local win = vim.api.nvim_get_current_win()
                client:request("textDocument/switchSourceHeader", { uri = vim.uri_from_bufnr(args.buf) },
                    function(err, uri)
                        if err then return vim.notify(err.message, vim.log.levels.ERROR) end
                        if type(uri) ~= "string" or uri == "" then return vim.notify("No matching source or header") end
                        if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == args.buf then
                            vim.api.nvim_win_call(win, function()
                                vim.cmd.edit({ args = { vim.uri_to_fname(uri) } })
                            end)
                        end
                    end, args.buf)
            end, { buffer = args.buf, desc = "Clangd switch header/source" })
        end
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename,
            { buffer = args.buf, desc = "Rename symbol" })
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action,
            { buffer = args.buf, desc = "Code action" })
        vim.keymap.set("n", "<leader>ci",
            function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end,
            { buffer = args.buf, desc = "Toggle inlay hints" })
    end,
})
--: }}} LSP configs

--: {{{ Git Signs
require("gitsigns").setup({
    on_attach = function(bufnr)
        local gs = require("gitsigns")
        vim.keymap.set("n", "]h", gs.next_hunk, { desc = "󰒭 Next Hunk", buffer = bufnr })
        vim.keymap.set("n", "[h", gs.prev_hunk, { desc = "󰒮 Previous Hunk", buffer = bufnr })
    end,
})
--: }}} Git Signs

--: {{{ Snacks
require("which-key").setup({ preset = "helix" })

require("snacks").setup({
    dashboard = {
        enabled = vim.fn.argc() == 0,
        sections = {
            { section = "header" },
            { section = "keys",   gap = 1, padding = 2 },
        },
    },
    indent = {
        enabled = true,
        indent = {
            only_scope = true,
            only_current = true,
        },
    },
    picker = {
        enabled = true,
        sources = {
            files = {
                hidden = true,
                exclude = { ".git", ".cache", "build", "node_modules" },
            },
        },
    },
    statuscolumn = {
        enabled = true,
        left = {},
        right = {
            "mark",
            "sign",
            "fold",
            "git"
        },
    },
})

for _, k in ipairs({
    -- Top Pickers & Explorer
    { "<leader><space>", function() Snacks.picker.smart() end,                                   desc = "Smart Find Files" },
    { "<leader>,",       function() Snacks.picker.buffers() end,                                 desc = "Buffers" },
    { "<leader>/",       function() Snacks.picker.grep() end,                                    desc = "Grep" },
    { "<leader>:",       function() Snacks.picker.command_history() end,                         desc = "Command History" },
    { "<leader>n",       function() Snacks.picker.notifications() end,                           desc = "Notification History" },
    { "<leader>e",       function() Snacks.explorer() end,                                       desc = "File Explorer" },
    -- find
    { "<leader>fb",      function() Snacks.picker.buffers() end,                                 desc = "Buffers" },
    { "<leader>fc",      function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find Config File" },
    { "<leader>ff",      function() Snacks.picker.files() end,                                   desc = "Find Files" },
    { "<leader>fg",      function() Snacks.picker.git_files() end,                               desc = "Find Git Files" },
    { "<leader>fp",      function() Snacks.picker.projects() end,                                desc = "Projects" },
    { "<leader>fr",      function() Snacks.picker.recent() end,                                  desc = "Recent" },
    -- git
    { "<leader>gb",      function() Snacks.picker.git_branches() end,                            desc = "Git Branches" },
    { "<leader>gl",      function() Snacks.picker.git_log() end,                                 desc = "Git Log" },
    { "<leader>gL",      function() Snacks.picker.git_log_line() end,                            desc = "Git Log Line" },
    { "<leader>gs",      function() Snacks.picker.git_status() end,                              desc = "Git Status" },
    { "<leader>gS",      function() Snacks.picker.git_stash() end,                               desc = "Git Stash" },
    { "<leader>gd",      function() Snacks.picker.git_diff() end,                                desc = "Git Diff (Hunks)" },
    { "<leader>gf",      function() Snacks.picker.git_log_file() end,                            desc = "Git Log File" },
    -- Grep
    { "<leader>sB",      function() Snacks.picker.grep_buffers() end,                            desc = "Grep Open Buffers" },
    { "<leader>sg",      function() Snacks.picker.grep() end,                                    desc = "Grep" },
    { "<leader>sw",      function() Snacks.picker.grep_word() end,                               desc = "Visual selection or word", mode = { "n", "x" } },
    -- search
    { '<leader>s"',      function() Snacks.picker.registers() end,                               desc = "Registers" },
    { '<leader>s/',      function() Snacks.picker.search_history() end,                          desc = "Search History" },
    { "<leader>sa",      function() Snacks.picker.autocmds() end,                                desc = "Autocmds" },
    { "<leader>sb",      function() Snacks.picker.lines() end,                                   desc = "Buffer Lines" },
    { "<leader>sc",      function() Snacks.picker.command_history() end,                         desc = "Command History" },
    { "<leader>sC",      function() Snacks.picker.commands() end,                                desc = "Commands" },
    { "<leader>sd",      function() Snacks.picker.diagnostics() end,                             desc = "Diagnostics" },
    { "<leader>sD",      function() Snacks.picker.diagnostics_buffer() end,                      desc = "Buffer Diagnostics" },
    { "<leader>sh",      function() Snacks.picker.help() end,                                    desc = "Help Pages" },
    { "<leader>sH",      function() Snacks.picker.highlights() end,                              desc = "Highlights" },
    { "<leader>si",      function() Snacks.picker.icons() end,                                   desc = "Icons" },
    { "<leader>sj",      function() Snacks.picker.jumps() end,                                   desc = "Jumps" },
    { "<leader>sk",      function() Snacks.picker.keymaps() end,                                 desc = "Keymaps" },
    { "<leader>sl",      function() Snacks.picker.loclist() end,                                 desc = "Location List" },
    { "<leader>sm",      function() Snacks.picker.marks() end,                                   desc = "Marks" },
    { "<leader>sM",      function() Snacks.picker.man() end,                                     desc = "Man Pages" },
    { "<leader>sq",      function() Snacks.picker.qflist() end,                                  desc = "Quickfix List" },
    { "<leader>sR",      function() Snacks.picker.resume() end,                                  desc = "Resume" },
    { "<leader>su",      function() Snacks.picker.undo() end,                                    desc = "Undo History" },
    { "<leader>uC",      function() Snacks.picker.colorschemes() end,                            desc = "Colorschemes" },
    -- LSP
    { "gd",              function() Snacks.picker.lsp_definitions() end,                         desc = "Goto Definition" },
    { "gD",              function() Snacks.picker.lsp_declarations() end,                        desc = "Goto Declaration" },
    { "gr",              function() Snacks.picker.lsp_references() end,                          desc = "References",               nowait = true },
    { "gI",              function() Snacks.picker.lsp_implementations() end,                     desc = "Goto Implementation" },
    { "gy",              function() Snacks.picker.lsp_type_definitions() end,                    desc = "Goto T[y]pe Definition" },
    { "gai",             function() Snacks.picker.lsp_incoming_calls() end,                      desc = "C[a]lls Incoming" },
    { "gao",             function() Snacks.picker.lsp_outgoing_calls() end,                      desc = "C[a]lls Outgoing" },
    { "<leader>ss",      function() Snacks.picker.lsp_symbols() end,                             desc = "LSP Symbols" },
    { "<leader>sS",      function() Snacks.picker.lsp_workspace_symbols() end,                   desc = "LSP Workspace Symbols" },
}) do
    vim.keymap.set(k.mode or "n", k[1], k[2], { desc = k.desc, nowait = k.nowait })
end
--: }}} Snacks

vim.cmd.colorscheme("gcca-selenized-light")

--: {{{ Status Sign Fold Nr

vim.o.foldcolumn = 'auto'
vim.o.signcolumn = 'yes'
vim.api.nvim_create_autocmd("WinNew", {
    callback = function() vim.schedule(clear_backgrounds) end,
})

vim.o.number = false

vim.opt.fillchars:append({ vert = '▏', eob = " " })

--: }}} Status Sign Fold Nr

--: {{{ Configuración básica
--: {{{ backup, swap y undo
; (function()
    if vim.uv.fs_stat('/Volumes/Shm') then
        vim.o.backupdir = '/Volumes/Shm/local_state/backup//'
        vim.o.directory = '/Volumes/Shm/local_state/swap/'
        vim.o.undodir = '/Volumes/Shm/local_state/undo/'
    else
        local home = os.getenv('HOME')
        if not home or home == '' then
            error('HOME is not set')
        end
        vim.o.backupdir = home .. '/.config/nvim/dot/backup//'
        vim.o.directory = home .. '/.config/nvim/dot/swap/'
        vim.o.undodir = home .. '/.config/nvim/dot/undo/'
    end
end)()
vim.o.backup = true
vim.o.swapfile = true
vim.o.undofile = true
--: }}} backup, swap y undo

vim.o.wildignorecase = true
vim.o.ignorecase = true
vim.o.smartcase = true

-- tabulación e indentación
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.smartindent = true
vim.o.wrap = false

vim.keymap.set('n', 'U', ':redo<CR>')
--: }}} Configuración básica

--: {{{ Keymaps
local copts = { noremap = true, silent = true }
local nopts = { noremap = false, silent = true }

vim.keymap.set('i', '<C-g>', '<Esc>:w<CR>', nopts)
vim.keymap.set('n', '<C-g>', ':w<CR>', nopts)
vim.keymap.set('n', '<C-k>', ':bprevious<CR>', copts)
vim.keymap.set('n', '<C-l>', ':bnext<CR>', copts)
vim.keymap.set('n', '<C-j>', ':silent! bp<bar>vsp<bar>silent! bn<bar>bd<CR>', copts)

vim.keymap.set('n', '<C-p>', function() Snacks.picker.files() end, copts)

--: }}} Keymaps

-- vim: set ts=4 sw=4 sts=4 et ft=lua fdm=marker:
