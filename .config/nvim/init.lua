vim.loader.enable()

-- general settings
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.o.clipboard = "unnamedplus"
vim.o.tabstop = 8
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.smartindent = true
vim.o.expandtab = true
vim.o.breakindent = true
vim.o.hlsearch = false
vim.o.number = true
vim.o.relativenumber = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.wo.signcolumn = "yes"
vim.o.termguicolors = true
vim.opt.colorcolumn = "80"
vim.opt.fillchars = { eob = " " }

-- better pasting
vim.keymap.set("x", "p", function() return 'pgv"' .. vim.v.register .. "y" end, { remap = false, expr = true })

-- remaps for dealing with word wrap
vim.keymap.set('n', '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- highlight on yank
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
    callback = function()
        vim.highlight.on_yank()
    end,
    group = highlight_group,
    pattern = '*',
})

-- remaps for d and c commands
vim.keymap.set({ 'n', 'v' }, 'd', '"_d')
vim.keymap.set({ 'n', 'v' }, 'c', '"_c')

-- lsp remaps
vim.keymap.set('n', '<leader>lr', vim.lsp.buf.rename)
vim.keymap.set('n', '<leader>ll', vim.lsp.codelens.run)
vim.keymap.set('n', '<leader>lf', vim.lsp.buf.format)

-- enable codelens
vim.lsp.codelens.enable(true)

-- diagnostic config
vim.diagnostic.config {
    virtual_text = false
}

-- plugins
vim.pack.add({
    -- neotree
    {
        src = 'https://github.com/nvim-neo-tree/neo-tree.nvim',
        version = vim.version.range('3')
    },
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/MunifTanjim/nui.nvim",
    "https://github.com/nvim-tree/nvim-web-devicons",
    -- catppuccin
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    -- cmp
    { src = "https://github.com/hrsh7th/nvim-cmp", name = "cmp" },
    "https://github.com/hrsh7th/cmp-path",
    "https://github.com/hrsh7th/cmp-nvim-lsp",
    -- nvim-lspconfig
    "https://github.com/neovim/nvim-lspconfig",
    -- lualine
    "https://github.com/nvim-lualine/lualine.nvim",
    -- buffer_manager
    "https://github.com/j-morano/buffer_manager.nvim",
    -- abolish
    "https://github.com/tpope/vim-abolish",
    -- comment
    "https://github.com/numtostr/comment.nvim",
    -- indent bankline
    "https://github.com/lukas-reineke/indent-blankline.nvim",
    -- autopairs
    "https://github.com/windwp/nvim-autopairs",
    -- surround
    "https://github.com/kylechui/nvim-surround",
    -- trouble
    "https://github.com/folke/trouble.nvim",
    -- multicursors
    "https://github.com/jake-stewart/multicursor.nvim",
    -- noice
    "https://github.com/folke/noice.nvim",
    -- nvim-recorder
    "https://github.com/DanRyba253/nvim-recorder",
    -- tree-sitter-manager
    "https://github.com/romus204/tree-sitter-manager.nvim",
    -- mini.align
    "https://github.com/nvim-mini/mini.align",
})

-- tree-sitter-manager
require("tree-sitter-manager").setup({
    ensure_installed = {"zig", "python", "regex", "bash", "odin"},
})

-- buffer manager
require("buffer_manager").setup({
    highlight = "Normal:Normal",
    win_extra_options = {
        winhighlight = "Normal:Normal",
    },
})
local ui = require("buffer_manager.ui")
vim.keymap.set('n', '<leader><Space>', ui.toggle_quick_menu)

-- multicursors
local mc = require("multicursor-nvim")
mc.setup()

vim.keymap.set({"n", "x"}, "<c-up>", function() mc.lineAddCursor(-1) end)
vim.keymap.set({"n", "x"}, "<c-down>", function() mc.lineAddCursor(1) end)
vim.keymap.set({"n", "x"}, "<c-n>", function() mc.matchAddCursor(1) end)
vim.keymap.set({"n", "x"}, "<c-s>", function() mc.matchSkipCursor(1) end)
vim.keymap.set({"n", "x"}, "<leader>a", mc.addCursorOperator)

local function searchVisualAddCursors(regex, prefix)
    regex = "\\%V" .. prefix .. regex .. "\\%V"
    mc.action(function(ctx)
        local mainCursor = ctx:mainCursor()
        vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
        mainCursor:setMode("n")
        vim.fn.search(regex, "w")
        local firstPos = vim.fn.getcurpos()
        local pos = firstPos
        repeat
            mainCursor:clone():setPos({ pos[2], pos[3] })
            vim.fn.search(regex, "w")
            pos = vim.fn.getcurpos()
        until firstPos[2] == pos[2] and firstPos[3] == pos[3]
        mainCursor:delete()
    end)
end

local setOpfunc = vim.fn[vim.api.nvim_exec2([[
  func s:setOpfunc(val)
    let &opfunc = a:val
  endfunc
  echon get(function('s:setOpfunc'), 'name')
]], { output = true }).output]

local function searchOpAddCursors(regex, prefix)
    setOpfunc(function()
        local new_start = vim.fn.getpos("'[")
        local new_end = vim.fn.getpos("']")
        local old_start = vim.fn.getpos("'<")
        local old_end = vim.fn.getpos("'>")
        if old_start[2] == 0 then
            local keys = vim.keycode("V<Esc>")
            vim.api.nvim_feedkeys(keys, "nx", false)
            old_start = vim.fn.getpos("'<")
            old_end = vim.fn.getpos("'>")
        end
        vim.fn.setpos("'<", new_start);
        vim.fn.setpos("'>", new_end);
        searchVisualAddCursors(regex, prefix)
        vim.fn.setpos("'<", old_start);
        vim.fn.setpos("'>", old_end);
    end)
    vim.fn.feedkeys("g@", "nt")
end

local function searchAddCursors(regex, prefix)
    local mode = vim.api.nvim_get_mode()
    if mode.mode == "n" then
        searchOpAddCursors(regex, prefix)
    else
        searchVisualAddCursors(regex, prefix)
    end
end

local function searchAddCursorsReg(reg, prefix)
    if not reg or reg == "" then
        vim.ui.input({prompt = "Search:"}, function(text)
            if not text or text == "" then return end
            searchAddCursors(text, prefix)
        end)
    else
        searchAddCursors(vim.fn.getreg(reg), prefix)
    end
end

vim.keymap.set({"n", "x"}, "<leader>/", function() searchAddCursorsReg("/", "") end)
vim.keymap.set({"n", "x"}, "<leader>p", function() searchAddCursorsReg('"', "\\V") end)
vim.keymap.set({"n", "x"}, "<leader>s", function() searchAddCursorsReg("", "\\V") end)

mc.addKeymapLayer(function(layerSet)
    layerSet("n", "<esc>", function()
        if not mc.cursorsEnabled() then
            mc.enableCursors()
        else
            mc.clearCursors()
        end
    end)
end)

-- mini.align
require('mini.align').setup({
    mappings = {
        start = 'ga',
        start_with_preview = 'gA',
    },
})

-- neotree
vim.keymap.set('n', '<leader>e', function() vim.cmd("Neotree toggle") end)

-- theme
vim.cmd.colorscheme "catppuccin-mocha"

-- nvim-recorder
local recorder = require("recorder")
recorder.setup({
    slots = {'a'},
    lessNotifications = true,
})

-- lualine
local function recStatus()
    return recorder.recordingStatus():sub(1, -5)
end

require("lualine").setup({
    options = {
        icons_enabled = false,
        theme = 'auto',
        component_separators = '|',
        section_separators = '',
        refresh = {
            events = {
                'WinEnter',
                'BufEnter',
                'BufWritePost',
                'SessionLoadPost',
                'FileChangedShellPost',
                'VimResized',
                'Filetype',
                'CursorMoved',
                'CursorMovedI',
                'ModeChanged',
                'RecordingEnter',
                'RecordingLeave',
            },
        },
    },
    sections = {
        lualine_x = {recStatus, 'encoding', 'filetype'},
    },
})

-- noice
require('noice').setup({
    cmdline = {
        view = "cmdline",
    },
    lsp = {
        override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
            ["cmp.entry.get_documentation"] = true,
        },
    },
    messages = {
        view_search = "mini",
    },
    routes = {
        {
            filter = {
                error = false,
                warning = false,
                cmdline = false,
                ["not"] = {
                    event = "cmdline",
                },
            },
            opts = { skip = true },
        },
    },
})

-- indent bankline
require("ibl").setup()

-- autopairs
require("nvim-autopairs").setup({})

-- trouble
local trouble = require("trouble")
vim.keymap.set('n', "<leader>ld", function() trouble.toggle("diagnostics") end)

-- nvim-cmp
local cmp = require('cmp')
cmp.setup {
    snippet = {
        expand = function(args)
            vim.snippet.expand(args.body)
        end,
    },
    completion = {
        completeopt = 'menu,menuone,noinsert',
    },
    mapping = cmp.mapping.preset.insert {
        ['<CR>'] = cmp.mapping.abort(),
        ['<Tab>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
        },
    },
    sources = {
        { name = 'nvim_lsp' },
        { name = 'path' },
    },
}

-- zig lsp
vim.lsp.config('zls', {
    settings = {
        zls = {
            enable_argument_placeholders = false,
        },
    },
})
vim.lsp.enable('zls');

vim.g.zig_fmt_autosave = 0
vim.api.nvim_create_autocmd('BufWritePre',{
    pattern = {"*.zig", "*.zon"},
    callback = function()
        vim.lsp.buf.format()
    end
})

-- python lsp
vim.lsp.enable('pyright')

-- lua lsp
vim.lsp.config('lua_ls', {
    on_init = function(client)
        if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
                path ~= vim.fn.stdpath('config')
                and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
            then
                return
            end
        end

        client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
            runtime = {
                version = 'LuaJIT',
                path = {
                    'lua/?.lua',
                    'lua/?/init.lua',
                },
            },
            workspace = {
                checkThirdParty = false,
                library = {
                    vim.env.VIMRUNTIME,
                },
            },
        })
    end,
    settings = {
        Lua = {},
    },
})
vim.lsp.enable('lua_ls')

--texlab
vim.lsp.config('texlab', {
    settings = {
        texlab = {
            forwardSearch = {
                executable = "zathura",
                args = {"--synctex-forward", "%l:1:%f", "%p"},
            },
            build = {
                executable = "tectonic",
                onSave = true,
                args = {
                    "-X",
                    "compile",
                    "%f",
                    "--synctex",
                    "--keep-logs",
                    "--keep-intermediates",
                    "--outdir",
                    "build",
                },
                pdfDirectory = "build",
                auxDirectory = "build",
            },
        },
    },
})
vim.lsp.enable("texlab")

-- odin lsp
vim.lsp.enable("ols")

-- html, css, js lsp
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

vim.lsp.config("html", {
    capabilities = capabilities,
})
vim.lsp.enable("html")

vim.lsp.config("cssls", {
    capabilities = capabilities,
})
vim.lsp.enable("cssls")
vim.lsp.enable("ts_ls")

-- dotnet lsp
vim.lsp.enable("csharp_ls")
