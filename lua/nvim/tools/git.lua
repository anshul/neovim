require('gitsigns').setup {
  signs = {
    add = { text = '▒' },
    change = { text = '▒' },
    delete = { text = '▒' },
    topdelete = { text = '▒' },
    changedelete = { text = '▒' },
  },
  signs_staged = {
    add = { text = '▒' },
    change = { text = '▒' },
    delete = { text = '▒' },
    topdelete = { text = '▒' },
    changedelete = { text = '▒' },
  },
  attach_to_untracked = false,
  current_line_blame = false,
  numhl = true,
  trouble = true,
}

require('codediff').setup {}

require('git-conflict').setup {
  default_commands = true,
  default_mappings = true,
}
