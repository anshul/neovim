vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.loader.enable()
require 'nvim.options'
if vim.g.vscode == nil then
  require 'nvim'
end
