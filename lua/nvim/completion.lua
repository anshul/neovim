local border = function(icon)
  return { { icon, 'WarningMsg' }, '─', '╮', '│', '╯', '─', '╰', '│' }
end
local winhighlight = 'Normal:Pmenu,CursorLine:PmenuSel,Search:None'

require('blink.cmp').setup {
  appearance = { nerd_font_variant = 'normal' },
  keymap = {
    preset = 'enter',
    ['<Tab>'] = {},
    ['<S-Tab>'] = {},
    ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
    ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },
    ['<C-j>'] = { 'snippet_forward', 'fallback_to_mappings' },
    ['<C-k>'] = { 'snippet_backward', 'fallback_to_mappings' },
  },
  signature = {
    enabled = true,
    window = { show_documentation = true, border = border '󰙎', winhighlight = winhighlight },
  },
  cmdline = {
    enabled = true,
    keymap = { preset = 'inherit' },
    completion = {
      list = { selection = { preselect = false } },
      menu = { auto_show = true },
      ghost_text = { enabled = false },
    },
  },
  completion = {
    list = { selection = { preselect = false } },
    menu = { border = border '󱐋', winhighlight = winhighlight },
    documentation = {
      auto_show = true,
      window = { border = border '󰙎', winhighlight = winhighlight },
    },
    ghost_text = { enabled = false },
    accept = { auto_brackets = { enabled = true, semantic_token_resolution = { enabled = true } } },
  },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
    per_filetype = { lua = { inherit_defaults = true, 'lazydev' } },
    providers = {
      lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
    },
  },
}

vim.keymap.set('i', '<Tab>', function()
  if not vim.lsp.inline_completion.get() then
    return '<Tab>'
  end
end, { expr = true, desc = 'Accept Copilot suggestion' })
vim.keymap.set('i', '<M-]>', function()
  vim.lsp.inline_completion.select { count = 1 }
end, { desc = 'Next Copilot suggestion' })
vim.keymap.set('i', '<M-[>', function()
  vim.lsp.inline_completion.select { count = -1 }
end, { desc = 'Previous Copilot suggestion' })

require('lze').load {
  {
    'lazydev.nvim',
    ft = 'lua',
    after = function()
      require('lazydev').setup {}
    end,
  },
}
