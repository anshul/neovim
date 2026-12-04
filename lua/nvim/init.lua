require 'nvim.theme'
require 'nvim.ui'
require 'nvim.editing'
require 'nvim.treesitter'
require 'nvim.lsp'
require 'nvim.completion'
require 'nvim.languages'
require 'nvim.git'
require 'nvim.tools'
require 'nvim.keymaps'
require 'nvim.autocmds'
require('mini.basics').setup {
  options = { extra_ui = true },
  autocommands = { basic = true, relnum_in_visual_mode = false },
}
