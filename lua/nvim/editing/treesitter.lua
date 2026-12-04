vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('nvim_treesitter_highlight', { clear = true }),
  callback = function(args)
    if not vim.b[args.buf].bigfile then
      pcall(vim.treesitter.start, args.buf)
    end
  end,
})

for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) and not vim.b[buf].bigfile then
    pcall(vim.treesitter.start, buf)
  end
end

require('nvim-treesitter-textobjects').setup {
  select = {
    lookahead = true,
  },
  move = {
    set_jumps = true,
  },
}

require('treesitter-context').setup {
  enable = true,
  max_lines = 0,
  mode = 'topline',
  separator = '-',
  on_attach = function(bufnr)
    return vim.bo[bufnr].filetype ~= 'markdown' and not vim.b[bufnr].bigfile
  end,
}

require('nvim-ts-autotag').setup {
  opts = {
    enable_close = true,
    enable_rename = true,
    enable_close_on_slash = true,
  },
}

require('ts-comments').setup {}
