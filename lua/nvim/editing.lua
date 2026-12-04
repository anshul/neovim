require('mini.ai').setup {}
require('mini.surround').setup { respect_selection_type = true, search_method = 'cover_or_nearest' }
require('mini.move').setup {}
require('mini.operators').setup { exchange = { prefix = 'ge' }, sort = { prefix = 'gS' } }
require('mini.pairs').setup {}
require('mini.bufremove').setup {}
require('mini.misc').setup {}
require('ts-comments').setup {}

require('better_escape').setup {
  default_mappings = false,
  mappings = {
    c = { j = { k = '<Esc>' } },
    i = { j = { k = '<Esc>' } },
    s = { j = { k = '<Esc>' } },
    v = { j = { k = '<Esc>' } },
  },
}

require('flash').setup {
  continue = false,
  modes = { char = { enabled = false }, search = { enabled = false } },
  jump = { autojump = false, history = false, jumplist = true, nohlsearch = true },
  label = { after = true, min_pattern_length = 0, rainbow = { enabled = false } },
}
vim.keymap.set({ 'n', 'o', 'x' }, 'S', function()
  require('flash').treesitter()
end, { desc = 'Flash treesitter' })
vim.keymap.set('o', 'r', function()
  require('flash').remote()
end, { desc = 'Flash remote' })
vim.keymap.set({ 'n', 'o', 'x' }, '<leader><leader>', function()
  require('flash').jump()
end, { desc = 'Flash jump' })

require('grapple').setup {
  show_icons = true,
  status = true,
  scope = 'git_branch',
  style = 'basename',
  always_show_path = false,
  separate_by_branch = true,
  win_opts = { border = 'rounded' },
}
do
  local map = function(lhs, cmd, desc, message)
    vim.keymap.set('n', lhs, function()
      vim.cmd('Grapple ' .. cmd)
      if message then
        vim.notify(message, vim.log.levels.INFO)
      end
    end, { desc = desc })
  end
  map('<leader>mm', 'tag', 'Grapple tag', 'Added to grapple')
  map('<leader>md', 'untag', 'Grapple delete tag', 'Removed from grapple')
  map('<leader>ml', 'open_tags', 'Grapple show')
  map(']g', 'cycle_forward', 'Grapple next', 'Grapple next')
  map('[g', 'cycle_backward', 'Grapple prev', 'Grapple prev')
  for i = 1, 4 do
    map('<leader>m' .. i, 'select index=' .. i, 'Grapple select ' .. i)
  end
end

local float_override = function(conf)
  return vim.tbl_deep_extend('force', conf, { zindex = 80 })
end
local oil_win = { border = 'rounded', max_height = 45, max_width = 80, override = float_override }
require('oil').setup {
  default_file_explorer = true,
  delete_to_trash = true,
  prompt_save_on_select_new_entry = true,
  skip_confirm_for_simple_edits = true,
  keymaps = { ['<C-x>'] = 'actions.select_split', ['<C-v>'] = 'actions.select_vsplit' },
  columns = { 'icon' },
  float = vim.tbl_extend('force', oil_win, { preview_split = 'above' }),
  confirmation = oil_win,
  progress = oil_win,
}
vim.keymap.set('n', '-', function()
  require('oil').open_float()
end, { desc = 'Open oil' })

local function comment_insert(key)
  return function()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line = vim.api.nvim_get_current_line()
    vim.api.nvim_win_set_cursor(0, { row, key == 'A' and math.max(#line - 1, 0) or #line:match '^%s*' })
    local ft = vim.bo.filetype
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if ok and parser then
      local pos = vim.api.nvim_win_get_cursor(0)
      local lang = parser:language_for_range({ pos[1] - 1, pos[2], pos[1] - 1, pos[2] }):lang()
      ft = vim.treesitter.language.get_filetypes(lang)[1] or ft
    end
    local cs = vim.filetype.get_option(ft, 'commentstring')
    local left, right = (cs ~= '' and cs or vim.bo.commentstring):match '^(.-)%%s(.-)$'
    if not left then
      return
    end
    left = left:gsub('%s*$', '') .. ' '
    right = right:gsub('^%s*', '')
    right = right ~= '' and ' ' .. right or ''
    if key == 'A' then
      vim.api.nvim_set_current_line(line .. ' ' .. left .. right)
      vim.api.nvim_win_set_cursor(0, { row, #line + 1 + #left })
    else
      local indent = line:match '^%s*'
      local target = key == 'o' and row or row - 1
      vim.api.nvim_buf_set_lines(0, target, target, false, { indent .. left .. right })
      vim.api.nvim_win_set_cursor(0, { target + 1, #indent + #left })
    end
    vim.cmd(right == '' and 'startinsert!' or 'startinsert')
  end
end
vim.keymap.set('n', 'gco', comment_insert 'o', { desc = 'Comment line below' })
vim.keymap.set('n', 'gcO', comment_insert 'O', { desc = 'Comment line above' })
vim.keymap.set('n', 'gcA', comment_insert 'A', { desc = 'Comment at end of line' })

require('inc_rename').setup { show_message = true }
require('marks').setup { default_mappings = true }
require('cloak').setup { enabled = true }
require('todo-comments').setup {
  merge_keywords = true,
  gui_style = { bg = 'BOLD', fg = 'NONE' },
  highlight = { before = '', after = 'fg', keyword = 'wide' },
  keywords = { QUESTION = { icon = '' } },
}
