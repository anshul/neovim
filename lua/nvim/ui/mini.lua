local icons = require 'mini.icons'
icons.setup {
  style = 'glyph',
}
icons.mock_nvim_web_devicons()

local notify = require 'mini.notify'
notify.setup {
  lsp_progress = {
    enable = true,
    duration_last = 1000,
  },
  window = {
    config = { border = 'rounded' },
    winblend = 0,
  },
}

local base_notify = notify.make_notify()
vim.notify = function(msg, level, opts)
  level = level or vim.log.levels.INFO
  local log_file = vim.fn.stdpath 'state' .. '/notify.log'
  local timestamp = os.date '%Y-%m-%d %H:%M:%S'
  local level_name = ({
    [vim.log.levels.DEBUG] = 'DEBUG',
    [vim.log.levels.INFO] = 'INFO',
    [vim.log.levels.WARN] = 'WARN',
    [vim.log.levels.ERROR] = 'ERROR',
  })[level] or 'INFO'
  local file = io.open(log_file, 'a')
  if file then
    file:write(string.format('[%s] %s: %s\n', timestamp, level_name, tostring(msg)))
    file:close()
  end
  return base_notify(msg, level, opts)
end

require('mini.bufremove').setup {}

require('mini.indentscope').setup {
  options = {
    try_as_border = true,
    border = 'both',
  },
  symbol = '╎',
}

local disabled_indentscope_fts = { 'ministarter', 'help', 'Outline', 'oil', 'Trouble', 'qf', '' }
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = vim.api.nvim_create_augroup('MiniIndentScopeDisable', { clear = true }),
  callback = function(opts)
    local ftype = vim.bo[opts.buf].filetype
    if vim.tbl_contains(disabled_indentscope_fts, ftype) then
      vim.b[opts.buf].miniindentscope_disable = true
    end
  end,
})

local starter = require 'mini.starter'
starter.setup {
  evaluate_single = true,
  items = {
    { name = 'Find File', action = 'FzfLua files', section = 'Actions' },
    { name = 'Find Text', action = 'FzfLua live_grep', section = 'Actions' },
    { name = 'Recent Files', action = 'FzfLua oldfiles', section = 'Actions' },
    { name = 'Git Files', action = 'FzfLua git_files', section = 'Actions' },
    { name = 'New File', action = 'ene | startinsert', section = 'Actions' },
    { name = 'Quit', action = 'qa', section = 'Actions' },
    starter.sections.recent_files(5, true),
  },
  content_hooks = {
    starter.gen_hook.adding_bullet '» ',
    starter.gen_hook.aligning('center', 'center'),
  },
}

require('mini.ai').setup {}

require('mini.basics').setup {
  options = { extra_ui = true },
  autocommands = {
    basic = true,
    relnum_in_visual_mode = false,
  },
}

require('mini.move').setup {}

require('mini.operators').setup {
  exchange = { prefix = 'ge' },
  sort = { prefix = 'gS' },
}

require('mini.surround').setup {
  respect_selection_type = true,
  search_method = 'cover_or_nearest',
}
