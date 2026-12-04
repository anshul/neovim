require('nvim-highlight-colors').setup {
  render = 'virtual',
  enable_tailwind = true,
  virtual_symbol = ' ',
  virtual_symbol_suffix = '',
}

local wk = require 'which-key'
wk.setup { preset = 'helix' }
wk.add {
  { '<leader>c', group = '+Claude' },
  { '<leader>d', group = '+DAP' },
  { '<leader>f', group = '+File search' },
  { '<leader>g', group = '+Git' },
  { '<leader>h', group = '+Git hunk' },
  { '<leader>i', group = '+Iron' },
  { '<leader>l', group = '+LSP' },
  { '<leader>m', group = '+Grapple / Mix' },
  { '<leader>n', group = '+Notes' },
  { '<Leader>q', group = '+Close' },
  { '<leader>r', group = '+Refactor / Rust' },
  { '<leader>s', group = '+Text search' },
  { '<leader>t', group = '+Pickers' },
  { '<leader>T', group = '+Terminal' },
  { '<leader>u', group = '+Misc.' },
  { '<leader>w', group = '+Windows' },
  { '<leader>x', group = '+Trouble' },
  { '<leader>z', group = '+Zen' },
  { '<leader>[', group = '+prev' },
  { '<leader>]', group = '+next' },
}

require('zen-mode').setup {
  plugins = {
    twilight = { enabled = false },
  },
  window = { backdrop = 1 },
}

require('render-markdown').setup {
  preset = 'obsidian',
  heading = {
    icons = {
      ' ',
      ' ',
      ' ',
      ' ',
      ' ',
      ' ',
    },
    position = 'inline',
    width = 'block',
    left_pad = 2,
    right_pad = 2,
    min_width = 80,
    border = true,
    border_virtual = true,
  },
  completions = { blink = { enabled = true } },
  indent = { enabled = false },
  code = {
    width = 'block',
    position = 'left',
    right_pad = 5,
    border = 'thick',
    min_width = 80,
  },
  bullet = {
    icons = { '◉', '●', '○', '◈', '◆', '◇' },
  },
  dash = { width = 100 },
  pipe_table = {
    preset = 'round',
    alignment_indicator = '┅',
  },
  checkbox = {
    checked = { scope_highlight = '@markup.strikethrough' },
  },
  file_types = { 'markdown', 'quarto' },
}
