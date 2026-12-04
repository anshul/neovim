vim.diagnostic.config {
  virtual_text = false,
  update_in_insert = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '',
      [vim.diagnostic.severity.WARN] = '',
      [vim.diagnostic.severity.INFO] = '',
      [vim.diagnostic.severity.HINT] = '',
    },
  },
  underline = true,
  severity_sort = true,
  float = {
    focusable = false,
    style = 'minimal',
    border = 'rounded',
    source = 'always',
    header = '',
    prefix = '',
  },
}

require('tiny-inline-diagnostic').setup {
  preset = 'simple',
  transparent_bg = true,
  options = {
    show_source = {
      enabled = false,
      if_many = false,
    },
    set_arrow_to_diag_color = true,
    use_icons_from_diagnostic = false,
    multilines = { enabled = true, always_show = true },
  },
}

require('trouble').setup {
  keys = {
    o = 'jump',
    ['<cr>'] = 'jump_close',
  },
}
