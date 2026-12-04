require('mini.icons').setup { style = 'glyph' }
MiniIcons.mock_nvim_web_devicons()

require('mini.notify').setup { window = { config = { border = 'rounded' } } }
do
  local notify = MiniNotify.make_notify {
    ERROR = { duration = 5000 },
    WARN = { duration = 4000 },
    INFO = { duration = 2500 },
  }
  local log_file = vim.fn.stdpath 'state' .. '/notify.log'
  local level_names = { 'TRACE', 'DEBUG', 'INFO', 'WARN', 'ERROR' }
  vim.notify = function(msg, level, opts)
    local file = io.open(log_file, 'a')
    if file then
      file:write(string.format('[%s] %s: %s\n', os.date '%Y-%m-%d %H:%M:%S', level_names[(level or 2) + 1] or 'INFO', msg))
      file:close()
    end
    return notify(msg, level, opts)
  end
end

vim.diagnostic.config {
  virtual_text = false,
  update_in_insert = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '',
      [vim.diagnostic.severity.WARN] = '',
      [vim.diagnostic.severity.INFO] = '',
      [vim.diagnostic.severity.HINT] = '',
    },
  },
  underline = true,
  severity_sort = true,
  float = { focusable = false, style = 'minimal', source = true, header = '', prefix = '' },
}

require('tiny-inline-diagnostic').setup {
  preset = 'simple',
  transparent_bg = true,
  options = {
    show_source = { enabled = false, if_many = false },
    set_arrow_to_diag_color = true,
    use_icons_from_diagnostic = false,
    multilines = { enabled = true, always_show = true },
  },
}

require('nvim-highlight-colors').setup {
  render = 'virtual',
  enable_tailwind = true,
  virtual_symbol = ' ',
  virtual_symbol_suffix = '',
}

require('mini.indentscope').setup {
  options = { try_as_border = true, border = 'both' },
  symbol = '╎',
}
do
  local disabled = { 'help', 'ministarter', '', 'Outline', 'oil', 'qf', 'Trouble', 'grapple' }
  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = vim.api.nvim_create_augroup('MiniIndentScopeDisable', { clear = true }),
    callback = function(args)
      if vim.tbl_contains(disabled, vim.bo[args.buf].filetype) then
        vim.b[args.buf].miniindentscope_disable = true
      end
    end,
  })
end

do
  local starter = require 'mini.starter'
  local action = function(name, run)
    return { name = name, action = run, section = 'Actions' }
  end
  starter.setup {
    header = table.concat({
      ' __  _ __  __ _  __  __',
      '|  \\| |\\ \\/ /| ||  \\/  |',
      '|_|\\__| \\__/ |_||_|\\/|_|',
    }, '\n'),
    items = {
      action('Find git file  <C-p>', function()
        require('nvim.pickers').git_files()
      end),
      action('Search  <C-f>', 'FzfLua live_grep'),
      action('Open file  <C-o>', 'FzfLua files'),
      action('New note  <C-n>', 'Obsidian new'),
      action('Find todos', 'TodoFzfLua'),
      action('Copilot sign in', 'LspCopilotSignIn'),
      action('Restore session', 'PossessionLoadCwd'),
      action('Quit', 'qa'),
      starter.sections.recent_files(8, true),
    },
    footer = '',
    content_hooks = {
      starter.gen_hook.adding_bullet(),
      starter.gen_hook.aligning('center', 'center'),
    },
  }
  vim.api.nvim_create_autocmd('User', {
    pattern = 'MiniStarterOpened',
    callback = function(args)
      for _, lhs in ipairs { '<C-p>', '<C-n>' } do
        pcall(vim.keymap.del, 'n', lhs, { buffer = args.buf })
      end
    end,
  })
end

local function grapple_status()
  local ok, grapple = pcall(require, 'grapple')
  if not ok then
    return ''
  end
  local text = grapple.statusline {} or ''
  local rhs = string.sub(text, 6):gsub('%s+$', '')
  if rhs == '' then
    return ''
  end
  return '󰛢 ' .. rhs
end

require('slimline').setup {
  style = 'bg',
  components = {
    left = { 'mode', 'git' },
    center = { 'path', grapple_status },
    right = { 'recording', 'diagnostics', 'filetype_lsp', 'progress' },
  },
  spaces = { components = '─', left = '', right = '' },
  sep = { hide = { first = false, last = false }, left = '', right = '' },
  configs = {
    mode = { verbose = true },
    path = { directory = true, icons = { folder = ' ', modified = '', read_only = '' } },
    git = { icons = { branch = '', added = ' ', modified = ' ', removed = ' ' } },
    diagnostics = { verbose = true, icons = { ERROR = ' ', WARN = ' ', HINT = ' ', INFO = ' ' } },
    filetype_lsp = {},
    progress = { follow = 'mode', column = false, icon = ' ' },
    recording = { hl = { primary = 'Error' }, icon = '󰻂 ' },
  },
}
do
  local colors = require('catppuccin.palettes').get_palette 'mocha'
  local set = function(name, fg, bg, style)
    vim.api.nvim_set_hl(0, name, vim.tbl_extend('force', { fg = fg, bg = bg }, style or {}))
  end
  local primary = { italic = true, bold = true }
  local bold = { bold = true }
  set('SlimlineModeNormal', colors.crust, colors.yellow, bold)
  set('SlimlineModeInsert', colors.crust, colors.green, bold)
  set('SlimlineModeVisual', colors.crust, colors.mauve, bold)
  set('SlimlineModeCommand', colors.crust, colors.peach, bold)
  set('SlimlineModePending', colors.crust, colors.red, bold)
  set('SlimlinePathPrimary', colors.crust, colors.mauve, primary)
  set('SlimlineGitPrimary', colors.crust, colors.blue, primary)
  set('SlimlineDiagnosticsPrimary', colors.crust, colors.peach, bold)
  set('SlimlineFiletype_lspPrimary', colors.crust, colors.green, primary)
  set('SlimlinePathSecondary', colors.text, colors.surface0)
  set('SlimlineGitSecondary', colors.text, colors.surface0)
  set('SlimlineDiagnosticsSecondary', colors.text, colors.surface0)
  set('SlimlineFiletype_lspSecondary', colors.text, colors.surface0)
end

require 'nvim.tabline'
require 'nvim.folding'

local wk = require 'which-key'
wk.setup { preset = 'helix' }
wk.add {
  {
    '<leader>?',
    function()
      wk.show { global = false }
    end,
    desc = 'Buffer Local Keymaps (which-key)',
  },
  { '<leader>c', group = '+Claude' },
  { '<leader>d', group = '+DAP' },
  { '<leader>e', group = '+Elixir' },
  { '<leader>f', group = '+File search' },
  { '<leader>g', group = '+Git' },
  { '<leader>h', group = '+Git hunk' },
  { '<leader>i', group = '+Iron' },
  { '<leader>l', group = '+LSP' },
  { '<leader>m', group = '+Grapple' },
  { '<leader>n', group = '+Notes' },
  { '<leader>p', group = '+Pos[session]' },
  { '<Leader>q', group = '+Close' },
  { '<leader>r', group = '+Refactor/Rust' },
  { '<leader>s', group = '+Text search' },
  { '<leader>t', group = '+Pickers' },
  { '<leader>T', group = '+Terminal' },
  { '<leader>u', group = '+Misc.' },
  { '<leader>x', group = '+Trouble' },
  { '<leader>z', group = '+Zen' },
}
