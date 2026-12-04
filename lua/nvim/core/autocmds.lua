local float = require 'nvim.core.float'

vim.api.nvim_create_autocmd('BufWinEnter', {
  callback = function()
    vim.cmd 'set formatoptions-=cro'
  end,
})

vim.api.nvim_create_autocmd('CmdWinEnter', {
  callback = function()
    vim.cmd 'quit'
  end,
})

local auto_resize_group = vim.api.nvim_create_augroup('_auto_resize', { clear = true })
vim.api.nvim_create_autocmd('VimResized', {
  group = auto_resize_group,
  pattern = '*',
  command = [[
    let _auto_resize_current_tab = tabpagenr()
    tabdo wincmd =
    execute 'tabnext' _auto_resize_current_tab
  ]],
})

local filetype_group = vim.api.nvim_create_augroup('_filetype_sane_defaults', { clear = true })

vim.api.nvim_create_autocmd('FileType', {
  group = filetype_group,
  pattern = { 'go' },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
    vim.opt_local.expandtab = false
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = filetype_group,
  pattern = { 'make', 'makefile' },
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = filetype_group,
  pattern = {
    'checkhealth',
    'git',
    'help',
    'lspinfo',
    'man',
    'neogitstatus',
    'netrw',
    'notify',
    'oil',
    'qf',
    'Trouble',
  },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.b[args.buf].miniindentscope_disable = true
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = args.buf, silent = true })
  end,
})

vim.api.nvim_create_autocmd({ 'WinEnter', 'WinNew' }, {
  callback = function()
    local win = vim.api.nvim_get_current_win()
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= '' then
      vim.api.nvim_set_option_value('winblend', 0, { win = win })
    end
  end,
})

vim.api.nvim_create_autocmd('BufReadPre', {
  group = vim.api.nvim_create_augroup('_bigfile', { clear = true }),
  callback = function(args)
    local name = vim.api.nvim_buf_get_name(args.buf)
    if name == '' then
      return
    end
    local stat = vim.uv.fs_stat(name)
    if stat and stat.size > 1024 * 1024 then
      vim.b[args.buf].bigfile = true
      vim.b[args.buf].miniindentscope_disable = true
      vim.b[args.buf].matchup_matchparen_enabled = 0
      vim.b[args.buf].ufo_disable = true
      vim.bo[args.buf].swapfile = false
      vim.bo[args.buf].undofile = false
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(args.buf) then
          pcall(vim.treesitter.stop, args.buf)
          vim.bo[args.buf].syntax = ''
        end
      end)
    end
  end,
})

vim.api.nvim_create_autocmd('User', {
  pattern = 'OilActionsPost',
  callback = function(event)
    if event.data and event.data.actions and event.data.actions.type == 'move' then
      local src = event.data.actions.src_url:gsub('^oil://', '')
      local dst = event.data.actions.dest_url:gsub('^oil://', '')
      float.on_rename_file(src, dst)
    end
  end,
})
