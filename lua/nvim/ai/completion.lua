require('blink.cmp').setup {
  appearance = { nerd_font_variant = 'normal' },
  keymap = {
    preset = 'enter',
    ['<Tab>'] = {
      function()
        if vim.lsp.inline_completion then
          return vim.lsp.inline_completion.get()
        end
        return false
      end,
      'fallback',
    },
    ['<S-Tab>'] = {},
    ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
    ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },
    ['<C-j>'] = { 'snippet_forward', 'fallback_to_mappings' },
    ['<C-k>'] = { 'snippet_backward', 'fallback_to_mappings' },
  },
  signature = {
    enabled = true,
    window = {
      show_documentation = true,
      border = {
        { '󰙎', 'WarningMsg' },
        '─',
        '╮',
        '│',
        '╯',
        '─',
        '╰',
        '│',
      },
      winhighlight = 'Normal:Pmenu,CursorLine:PmenuSel,Search:None',
    },
  },
  cmdline = {
    enabled = true,
    keymap = { preset = 'cmdline' },
    completion = {
      list = { selection = { preselect = false } },
      menu = { auto_show = true },
      ghost_text = { enabled = false },
    },
  },
  completion = {
    list = { selection = { preselect = false } },
    menu = {
      border = {
        { '󱐋', 'WarningMsg' },
        '─',
        '╮',
        '│',
        '╯',
        '─',
        '╰',
        '│',
      },
      winhighlight = 'Normal:Pmenu,CursorLine:PmenuSel,Search:None',
    },
    documentation = {
      auto_show = true,
      window = {
        border = {
          { '󰙎', 'WarningMsg' },
          '─',
          '╮',
          '│',
          '╯',
          '─',
          '╰',
          '│',
        },
        winhighlight = 'Normal:Pmenu,CursorLine:PmenuSel,Search:None',
      },
    },
    ghost_text = { enabled = false },
    accept = {
      auto_brackets = {
        enabled = true,
        semantic_token_resolution = { enabled = true },
      },
    },
  },
  sources = {
    default = {
      'lazydev',
      'lsp',
      'path',
      'snippets',
      'buffer',
    },
    providers = {
      lazydev = {
        name = 'LazyDev',
        module = 'lazydev.integrations.blink',
        score_offset = 100,
      },
    },
  },
}
