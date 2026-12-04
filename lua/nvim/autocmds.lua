vim.api.nvim_create_autocmd({ 'BufWinEnter' }, {
  callback = function()
    vim.cmd 'set formatoptions-=cro'
  end,
})

vim.api.nvim_create_autocmd({ 'CmdWinEnter' }, {
  callback = function()
    vim.cmd 'quit'
  end,
})

local auto_resize_group = vim.api.nvim_create_augroup('_auto_resize', { clear = true })
vim.api.nvim_create_autocmd({ 'VimResized' }, {
  group = auto_resize_group,
  pattern = '*',
  command = [[
          let _auto_resize_current_tab = tabpagenr()
          tabdo wincmd =
          execute 'tabnext' _auto_resize_current_tab
        ]],
})

local filetype_group = vim.api.nvim_create_augroup('_filetype_sane_defaults', { clear = true })

vim.api.nvim_create_autocmd({ 'FileType' }, {
  group = filetype_group,
  pattern = { 'go' },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
    vim.opt_local.expandtab = false
  end,
})

vim.api.nvim_create_autocmd({ 'FileType' }, {
  group = filetype_group,
  pattern = { 'make', 'makefile' },
  callback = function()
    vim.opt_local.expandtab = false
  end,
})
vim.api.nvim_create_autocmd({ 'FileType' }, {
  group = filetype_group,
  pattern = {
    'alpha',
    'dashboard',
    'DressingSelect',
    'git',
    'help',
    'Jaq',
    'lir',
    'lspinfo',
    'man',
    'neogitstatus',
    'netrw',
    'notify',
    'oil',
    'qf',
    'spectre_panel',
    'toggleterm',
    'Trouble',
  },
  callback = function()
    vim.cmd [[
      nnoremap <silent> <buffer> q :close<CR>
      set nobuflisted
    ]]
    vim.b.miniindentscope_disable = true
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
  callback = function(args)
    local stat = vim.uv.fs_stat(args.match)
    if stat and stat.size > 1024 * 1024 then
      vim.b[args.buf].large_file = true
      vim.b[args.buf].miniindentscope_disable = true
      vim.notify(('Large file (%d KB): treesitter and folding disabled'):format(stat.size / 1024))
    end
  end,
})
