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
vim.cmd.colorscheme "catppuccin-mocha"
vim.keymap.set("x", "p", function() return 'pgv"' .. vim.v.register .. "y" end, { remap = false, expr = true })
-- Remaps for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set('n', '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
-- Highlight on yank
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
    callback = function()
        vim.highlight.on_yank()
    end,
    group = highlight_group,
    pattern = '*',
})
-- Remap for d and c 
vim.keymap.set({ 'n', 'v' }, 'd', '"_d')
vim.keymap.set({ 'n', 'v' }, 'c', '"_c')
-- Buffer manager remaps
local ui = require("buffer_manager.ui")
vim.keymap.set('n', '<leader><Space>', ui.toggle_quick_menu)
-- Neotree remaps
vim.keymap.set('n', '<leader>e', function() vim.cmd("Neotree toggle") end)
-- Actions preview remaps
local preview = require("actions-preview")
vim.keymap.set('n', "<leader>la", preview.code_actions)
-- Trouble remaps
local trouble = require("trouble")
vim.keymap.set('n', "<leader>ld", function() trouble.toggle("diagnostics") end)
-- Codeium remaps
vim.keymap.set('i', '<C-g>', function() return vim.fn['codeium#Accept']() end, { expr = true, silent = true })
vim.keymap.set('i', '<c-;>', function() return vim.fn['codeium#CycleCompletions'](1) end, { expr = true, silent = true })
vim.keymap.set('i', '<c-,>', function() return vim.fn['codeium#CycleCompletions'](-1) end, { expr = true, silent = true })
vim.keymap.set('i', '<c-x>', function() return vim.fn['codeium#Clear']() end, { expr = true, silent = true })
vim.g.codeium_disable_bindings = 1
-- LSP remaps
vim.keymap.set('n', '<leader>lr', vim.lsp.buf.rename)
vim.keymap.set('n', '<leader>ll', vim.lsp.codelens.run)
vim.keymap.set('n', '<leader>lf', vim.lsp.buf.format)
-- refresh codelens on TextChanged and InsertLeave as well
vim.api.nvim_create_autocmd({ 'TextChanged', 'InsertLeave' }, {
    buffer = bufnr,
    callback = vim.lsp.codelens.refresh,
})
-- trigger codelens refresh
vim.api.nvim_exec_autocmds('User', { pattern = 'LspAttached' })
-- Configure nvim-cmp and luasnip
local cmp = require 'cmp'
local luasnip = require 'luasnip'
require('luasnip.loaders.from_vscode').lazy_load()
luasnip.config.setup {}
local haskell_snippets = require('haskell-snippets').all
luasnip.add_snippets('haskell', haskell_snippets, { key = 'haskell' })
cmp.setup {
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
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
        { name = 'luasnip' },
        { name = 'path' },
    },
}
-- Diagnostic settings
vim.diagnostic.config {
  virtual_text = false
}
-- haskell LSP settings
vim.lsp.enable('hls');

-- zig LSP config
vim.lsp.enable('zls');
vim.g.zig_fmt_autosave = 0
vim.api.nvim_create_autocmd('BufWritePre',{
  pattern = {"*.zig", "*.zon"},
  callback = function(ev)
    vim.lsp.buf.format()
  end
})

-- vue LSP config
local vue_language_server_path = '/usr/lib/node_modules/@vue/language-server'
local tsserver_filetypes = { 'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue' }
local vue_plugin = {
  name = '@vue/typescript-plugin',
  location = vue_language_server_path,
  languages = { 'vue' },
  configNamespace = 'typescript',
}
local vtsls_config = {
  settings = {
    vtsls = {
      tsserver = {
        globalPlugins = {
          vue_plugin,
        },
      },
    },
  },
  filetypes = tsserver_filetypes,
}

-- python lsp
vim.lsp.enable('pyright')

-- vue lsp
vim.lsp.config('vtsls', vtsls_config)
vim.lsp.config('vue_ls', {})
vim.lsp.enable({'vtsls', 'vue_ls'})

-- qml lsp
vim.lsp.config('qmlls', {})

-- typst
local function create_tinymist_command(command_name, client, bufnr)
  local export_type = command_name:match 'tinymist%.export(%w+)'
  local info_type = command_name:match 'tinymist%.(%w+)'
  local cmd_display = export_type or info_type:gsub('^get', 'Get'):gsub('^pin', 'Pin')
  ---@return nil
  local function run_tinymist_command()
    local arguments = { vim.api.nvim_buf_get_name(bufnr) }
    local title_str = export_type and ('Export ' .. cmd_display) or cmd_display
    ---@type lsp.Handler
    local function handler(err, res)
      if err then
        return vim.notify(err.code .. ': ' .. err.message, vim.log.levels.ERROR)
      end
      vim.notify(vim.inspect(res), vim.log.levels.INFO)
    end
    return client:exec_cmd({
      title = title_str,
      command = command_name,
      arguments = arguments,
    }, { bufnr = bufnr }, handler)
  end
  -- Construct a readable command name/desc
  local cmd_name = export_type and ('TinymistExport' .. cmd_display) or ('Tinymist' .. cmd_display) ---@type string
  local cmd_desc = export_type and ('Export to ' .. cmd_display) or ('Get ' .. cmd_display) ---@type string
  return run_tinymist_command, cmd_name, cmd_desc
end

---@type vim.lsp.Config
vim.lsp.config("tinymist", {
  cmd = { 'tinymist' },
  filetypes = { 'typst' },
  root_markers = { '.git' },
  settings = {
      formatterMode = "typstyle",
      formatterIndentSize = 4,
      formatterPrintWidth = 80,
      lint = {
          enabled = true
      },
  },
  on_attach = function(client, bufnr)
    client.server_capabilities.codeLensProvider = false
    for _, command in ipairs {
      -- 'tinymist.exportSvg',
      -- 'tinymist.exportPng',
      'tinymist.exportPdf',
      -- 'tinymist.exportMarkdown',
      -- 'tinymist.exportText',
      -- 'tinymist.exportQuery',
      -- 'tinymist.exportAnsiHighlight',
      -- 'tinymist.getServerInfo',
      -- 'tinymist.getDocumentTrace',
      -- 'tinymist.getWorkspaceLabels',
      -- 'tinymist.getDocumentMetrics',
      -- 'tinymist.pinMain',
    } do
      local cmd_func, cmd_name, cmd_desc = create_tinymist_command(command, client, bufnr)
      vim.api.nvim_buf_create_user_command(bufnr, cmd_name, cmd_func, { nargs = 0, desc = cmd_desc })
    end
  end,
})
vim.lsp.enable("tinymist")
vim.api.nvim_create_autocmd('BufWritePre',{
  pattern = {"*.typ"},
  callback = function(ev)
    vim.lsp.buf.format()
  end
})
