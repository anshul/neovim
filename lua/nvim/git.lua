local block = '▒'
local signs = {
  add = { text = block },
  change = { text = block },
  delete = { text = block },
  topdelete = { text = block },
  changedelete = { text = block },
}
local gitsigns = require 'gitsigns'
gitsigns.setup {
  signs = signs,
  signs_staged = signs,
  attach_to_untracked = false,
  current_line_blame = false,
  numhl = true,
  trouble = true,
}
do
  local map = function(lhs, fn, desc)
    vim.keymap.set('n', lhs, fn, { desc = desc })
  end
  map(']h', function()
    gitsigns.nav_hunk 'next'
  end, 'Next hunk')
  map('[h', function()
    gitsigns.nav_hunk 'prev'
  end, 'Previous hunk')
  map('<leader>hp', gitsigns.preview_hunk, 'Preview hunk')
  map('<leader>hP', gitsigns.preview_hunk_inline, 'Preview hunk (inline)')
  map('<leader>hs', gitsigns.stage_hunk, 'Stage hunk')
  map('<leader>hu', gitsigns.undo_stage_hunk, 'Undo stage hunk')
  map('<leader>hr', gitsigns.reset_hunk, 'Reset hunk')
  map('<leader>ga', gitsigns.stage_buffer, 'Stage buffer')
  map('<leader>gr', gitsigns.reset_buffer, 'Reset buffer')
  map('<leader>gb', gitsigns.blame_line, 'Git blame line')
end

require('git-conflict').setup { default_commands = true, default_mappings = true }

require('lze').load {
  {
    'codediff.nvim',
    cmd = { 'CodeDiff' },
    dep_of = { 'neogit' },
    keys = { { '<leader>gd', '<cmd>CodeDiff<cr>', desc = 'Diff view' } },
    after = function()
      require('codediff').setup {}
    end,
  },
  {
    'neogit',
    cmd = { 'Neogit' },
    keys = {
      { '<leader>gg', '<cmd>Neogit kind=floating<cr>', desc = 'Neogit' },
      { '<leader>gc', '<cmd>Neogit commit<cr>', desc = 'Neogit commit' },
    },
    after = function()
      require('neogit').setup {
        commit_editor = { kind = 'floating' },
        diff_viewer = 'codediff',
        integrations = { codediff = true, fzf_lua = true },
      }
    end,
  },
  {
    'octo.nvim',
    cmd = { 'Octo' },
    after = function()
      require('octo').setup { picker = 'fzf-lua', suppress_missing_scope = { projects_v2 = true } }
    end,
  },
}
