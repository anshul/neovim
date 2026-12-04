vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('_lang_elixir', { clear = true }),
  pattern = { 'elixir', 'eelixir', 'heex', 'surface' },
  callback = function(args)
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
    vim.opt_local.expandtab = true

    local opts = { buffer = args.buf, silent = true }
    vim.keymap.set('n', '<leader>mc', '<cmd>terminal mix compile<cr>', vim.tbl_extend('force', opts, { desc = 'Mix compile' }))
    vim.keymap.set('n', '<leader>mt', '<cmd>terminal mix test<cr>', vim.tbl_extend('force', opts, { desc = 'Mix test' }))
    vim.keymap.set('n', '<leader>mD', '<cmd>terminal mix deps.get<cr>', vim.tbl_extend('force', opts, { desc = 'Mix deps.get' }))
    vim.keymap.set('n', '<leader>mf', '<cmd>terminal mix format<cr>', vim.tbl_extend('force', opts, { desc = 'Mix format' }))
  end,
})
