vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('_lang_ruby', { clear = true }),
  pattern = { 'ruby', 'eruby' },
  callback = function()
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab = true
  end,
})
