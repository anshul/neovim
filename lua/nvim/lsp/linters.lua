local lint = require 'lint'

lint.linters_by_ft = {
  text = {},
  markdown = {},
  rst = { 'vale' },
  nix = { 'nix' },
  css = { 'stylelint' },
  scss = { 'stylelint' },
  dockerfile = { 'hadolint' },
  elixir = { 'credo' },
}

vim.api.nvim_create_autocmd('BufWritePost', {
  group = vim.api.nvim_create_augroup('_nvim_lint', { clear = true }),
  callback = function()
    if vim.bo.filetype == 'elixir' and vim.fn.executable 'mix' == 0 then
      return
    end
    lint.try_lint()
  end,
})
