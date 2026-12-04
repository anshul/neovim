require('better_escape').setup {
  default_mappings = false,
  mappings = {
    c = { j = { k = '<Esc>' } },
    i = { j = { k = '<Esc>' } },
    s = { j = { k = '<Esc>' } },
    v = { j = { k = '<Esc>' } },
  },
}

require('nvim-autopairs').setup {
  check_ts = true,
}

require('treesj').setup {
  use_default_keymaps = false,
}

require('flash').setup {
  continue = false,
  modes = {
    char = { enabled = false },
    search = { enabled = false },
  },
  jump = {
    autojump = false,
    history = false,
    jumplist = true,
    nohlsearch = true,
  },
  label = {
    after = true,
    min_pattern_length = 0,
    rainbow = { enabled = false },
  },
}

require('neogen').setup {
  snippet_engine = 'nvim',
  languages = {
    python = { template = { annotation_convention = 'numpydoc' } },
    typescript = { template = { annotation_convention = 'tsdoc' } },
    typescriptreact = { template = { annotation_convention = 'tsdoc' } },
  },
}

require('todo-comments').setup {
  merge_keywords = true,
  gui_style = {
    bg = 'BOLD',
    fg = 'NONE',
  },
  highlight = {
    before = '',
    after = 'fg',
    keyword = 'wide',
  },
  keywords = {
    QUESTION = { icon = '' },
  },
}

require('outline').setup {
  symbols = {
    icon_source = 'lspkind',
    filter = {
      default = { 'String', 'Variable', exclude = true },
    },
  },
  keymaps = {
    goto_location = 'e',
    peek_location = '<Cr>',
    fold = 'h',
    unfold = 'l',
    fold_toggle = 'o',
  },
}

require('cloak').setup {
  enabled = true,
}

require('marks').setup {
  default_mappings = true,
}

require('bqf').setup {
  auto_enable = true,
}

require('refactoring').setup {}
require('ssr').setup {}
require('img-clip').setup {
  show_dir_path_in_prompt = true,
}
require('timber').setup {}
