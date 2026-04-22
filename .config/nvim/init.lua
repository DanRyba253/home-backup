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
    -- multipointers
    "https://github.com/mg979/vim-visual-multi", 
    -- noice
    "https://github.com/folke/noice.nvim",
    -- nvim-treesitter
    "https://github.com/nvim-treesitter/nvim-treesitter",
})

-- treesitter parsers
require("nvim-treesitter").install {'vim', 'regex', 'lua', 'bash', 'markdown', 'markdown_inline'}

-- buffer manager
require("buffer_manager").setup({
    highlight = "Normal:Normal",
    win_extra_options = {
        winhighlight = "Normal:Normal",
    },
})
local ui = require("buffer_manager.ui")
vim.keymap.set('n', '<leader><Space>', ui.toggle_quick_menu)

-- neotree
vim.keymap.set('n', '<leader>e', function() vim.cmd("Neotree toggle") end)

-- theme
vim.cmd.colorscheme "catppuccin-mocha"

-- lualine
function isRecording ()
  local reg = vim.fn.reg_recording()
  if reg == "" then return "" end
  return "recording to " .. reg
end

lualine = require('lualine')

lualine.setup({
    options = {
        icons_enabled = false,
        theme = 'auto',
        component_separators = '|',
        section_separators = '',
    },
    sections = {
        lualine_b = {isRecording, 'branch', 'diff', 'diagnostics'},
    }
})

vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
    callback = function()
        lualine.refresh({
            place = { "statusline" },
        })
    end,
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

-- zig LSP
vim.lsp.enable('zls');
vim.lsp.config('zls', {
    settings = {
        zls = {
            enable_argument_placeholders = false,
        },
    },
})
vim.g.zig_fmt_autosave = 0
vim.api.nvim_create_autocmd('BufWritePre',{
  pattern = {"*.zig", "*.zon"},
  callback = function(ev)
    vim.lsp.buf.format()
  end
})

-- python LSP
vim.lsp.enable('pyright')

