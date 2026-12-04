local fzf = require 'fzf-lua'
fzf.setup {
  'border-fused',
  defaults = {
    file_icons = 'mini',
  },
  winopts = {
    height = 0.85,
    width = 0.85,
    border = 'rounded',
    preview = {
      border = 'rounded',
    },
  },
  fzf_opts = {
    ['--layout'] = 'reverse',
  },
}
fzf.register_ui_select()

require('oil').setup {
  default_file_explorer = true,
  delete_to_trash = true,
  prompt_save_on_select_new_entry = true,
  skip_confirm_for_simple_edits = true,
  keymaps = {
    ['<C-x>'] = 'actions.select_split',
    ['<C-v>'] = 'actions.select_vsplit',
  },
  columns = { 'icon' },
  float = {
    border = 'rounded',
    max_height = 45,
    max_width = 80,
    preview_split = 'above',
    override = function(conf)
      return vim.tbl_deep_extend('force', conf, { zindex = 80 })
    end,
  },
  preview = {
    border = 'rounded',
    max_height = 45,
    max_width = 80,
    override = function(conf)
      return vim.tbl_deep_extend('force', conf, { zindex = 80 })
    end,
  },
  progress = {
    border = 'rounded',
    max_height = 45,
    max_width = 80,
    override = function(conf)
      return vim.tbl_deep_extend('force', conf, { zindex = 80 })
    end,
  },
}

require('grapple').setup {
  leader_key = '<leader>m',
  show_icons = true,
  status = true,
  scope = 'git_branch',
  style = 'basename',
  always_show_path = false,
  separate_by_branch = true,
  win_opts = {
    border = 'rounded',
  },
}
