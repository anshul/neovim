local float = require 'nvim.core.float'
local fzf = require 'fzf-lua'

local function map(mode, key, action, opts)
  local options = { noremap = true, silent = true }
  if opts then
    options = vim.tbl_extend('force', options, opts)
  end
  vim.keymap.set(mode, key, action, options)
end

map('n', '<Space>', '<Nop>')

map('n', '<Leader>wv', '<cmd>vsplit<CR>', { desc = 'Vertical split' })
map('n', '<Leader>ws', '<cmd>split<CR>', { desc = 'Horizontal split' })

map('n', '<C-h>', '<C-w>h', { desc = 'Move to the window on the left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Move to the window below' })
map('n', '<C-k>', '<C-w>k', { desc = 'Move to the window above' })
map('n', '<C-l>', '<C-w>l', { desc = 'Move to the window on the right' })

map('n', '<Leader>uw', '<cmd>set wrap!<CR>', { desc = 'Toggle wrap' })
map('n', '<Leader>us', '<cmd>set spell!<CR>', { desc = 'Toggle spell check' })

map('n', '[t', '<cmd>tabprevious<CR>', { desc = 'Previous tab' })
map('n', ']t', '<cmd>tabnext<CR>', { desc = 'Next tab' })
map('n', '<C-t>', '<cmd>tabnew<CR>', { desc = 'New tab' })

map('n', '<C-Up>', '<cmd>resize +4<CR>', { desc = 'Increase window height' })
map('n', '<C-Down>', '<cmd>resize -4<CR>', { desc = 'Decrease window height' })
map('n', '<C-Left>', '<cmd>vertical resize +4<CR>', { desc = 'Increase window width' })
map('n', '<C-Right>', '<cmd>vertical resize -4<CR>', { desc = 'Decrease window width' })
map('n', '<Leader>w=', '<cmd>tabdo wincmd =<CR>', { desc = 'Window auto resize' })

map('n', '[b', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', ']b', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<M-Left>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<M-Right>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<D-Left>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<D-Right>', '<cmd>bnext<CR>', { desc = 'Next buffer' })

map('n', '<C-s>', '<cmd>w<CR>', { desc = 'Save file' })
map('n', '<C-d>', function()
  require('mini.bufremove').delete(0, false)
end, { desc = 'Close buffer' })
map('n', '<D-d>', function()
  require('mini.bufremove').delete(0, false)
end, { desc = 'Close buffer' })

map('n', '<Leader>qb', function()
  require('mini.bufremove').delete(0, false)
end, { desc = 'Delete buffer' })
map('n', '<Leader>qB', float.bufdelete_all, { desc = 'Delete all buffers' })
map('n', '<Leader>qw', '<cmd>q<CR>', { desc = 'Close window' })
map('n', '<Leader>qt', '<cmd>tabclose<CR>', { desc = 'Close tab' })
map('n', '<Leader>qa', '<cmd>qa<CR>', { desc = 'Close all and quit' })

map('v', '<', '<gv', { desc = 'Indent left' })
map('v', '>', '>gv', { desc = 'Indent right' })

map('n', 'Q', '@qj', { desc = 'Run q macro' })
map('x', 'Q', ':norm @q<CR>', { desc = 'Run q macro' })

map('n', '<D-S-V>', '"+p', { desc = 'Paste from global clipboard' })
map('i', '<D-S-V>', '<C-r>+', { desc = 'Paste from global clipboard' })
map('n', '<C-S-V>', '"+p', { desc = 'Paste from global clipboard' })
map('i', '<C-S-V>', '<C-r>+', { desc = 'Paste from global clipboard' })

map('n', '<C-S-C>', '"+y', { desc = 'Copy to global clipboard' })
map('v', '<C-S-C>', '"+y', { desc = 'Copy to global clipboard' })
map('n', '<D-S-C>', '"+y', { desc = 'Copy to global clipboard' })
map('v', '<D-S-C>', '"+y', { desc = 'Copy to global clipboard' })

map('n', '<C-o>', function()
  fzf.files()
end, { desc = 'File finder' })
map('n', '<C-p>', function()
  fzf.git_files { cmd = 'git ls-files --exclude-standard --cached --others' }
end, { desc = 'Git finder' })
map('n', '<C-f>', function()
  fzf.live_grep()
end, { desc = 'Grep search' })
map('n', '<C-b>', function()
  fzf.buffers()
end, { desc = 'Buffer finder' })
map('n', '<C-x>', '<cmd>Trouble diagnostics toggle focus=true<cr>', { desc = 'Diagnostics list' })

map('n', '<leader>o', function()
  fzf.git_files { cmd = 'git ls-files --exclude-standard --cached --others' }
end, { desc = 'Find git files' })
map('n', '<leader>b', function()
  fzf.buffers()
end, { desc = 'Find buffers' })
map('n', '<leader>ff', function()
  fzf.files()
end, { desc = 'Find files' })
map('n', '<leader>fb', function()
  fzf.buffers()
end, { desc = 'Find buffers' })
map('n', '<leader>fg', function()
  fzf.git_files()
end, { desc = 'Find git files' })
map('n', '<leader>fj', function()
  fzf.jumps()
end, { desc = 'Jumplist' })
map('n', '<leader>fm', function()
  fzf.marks()
end, { desc = 'Marks' })

map('n', '<leader>sg', function()
  fzf.live_grep()
end, { desc = 'Grep search (all)' })
map('n', '<leader>sf', function()
  fzf.blines()
end, { desc = 'Grep search (current file)' })
map('n', '<leader>sb', function()
  fzf.lines()
end, { desc = 'Grep search (buffers)' })
map('n', '<leader>st', function()
  fzf.grep { search = 'TODO|HACK|PERF|NOTE|FIX|WARNING|QUESTION', no_esc = true, prompt = 'Todos> ' }
end, { desc = 'Find todos' })
map({ 'n', 'v', 'x' }, '<leader>sR', function()
  require('ssr').open()
end, { desc = 'SSR (structured) replace' })

map('n', '<leader>tc', function()
  fzf.command_history()
end, { desc = 'Search command history' })
map('n', '<leader>tr', function()
  fzf.registers()
end, { desc = 'Search registers' })
map('n', '<leader>tu', function()
  fzf.undotree()
end, { desc = 'Undo history' })
map('n', '<leader>th', function()
  fzf.helptags()
end, { desc = 'Search help' })
map('n', '<leader>tH', function()
  fzf.highlights()
end, { desc = 'Search highlights' })
map('n', '<leader>tk', function()
  fzf.keymaps()
end, { desc = 'Search keymaps' })

map('n', '<leader>gL', function()
  fzf.git_commits()
end, { desc = 'Git log' })
map('n', '<leader>gf', function()
  fzf.git_bcommits()
end, { desc = 'Git log file' })
map('n', '<leader>gb', function()
  require('gitsigns').blame_line { full = true }
end, { desc = 'Git blame line' })
map('n', '<leader>gl', float.lazygit, { desc = 'LazyGit' })
map('n', '<leader>go', float.gitbrowse, { desc = 'Git browse' })
map('n', '<leader>gd', '<cmd>CodeDiff<cr>', { desc = 'CodeDiff' })
map('n', '<leader>ga', function()
  require('gitsigns').stage_buffer()
end, { desc = 'Stage buffer' })
map('n', '<leader>gr', function()
  require('gitsigns').reset_buffer()
end, { desc = 'Reset buffer' })

map('n', ']h', function()
  require('gitsigns').nav_hunk 'next'
end, { desc = 'Next hunk' })
map('n', '[h', function()
  require('gitsigns').nav_hunk 'prev'
end, { desc = 'Previous hunk' })
map('n', '<leader>hp', function()
  require('gitsigns').preview_hunk()
end, { desc = 'Preview hunk' })
map('n', '<leader>hP', function()
  require('gitsigns').preview_hunk_inline()
end, { desc = 'Preview hunk (inline)' })
map('n', '<leader>hs', function()
  require('gitsigns').stage_hunk()
end, { desc = 'Stage hunk' })
map('n', '<leader>hu', function()
  require('gitsigns').undo_stage_hunk()
end, { desc = 'Undo stage hunk' })
map('n', '<leader>hr', function()
  require('gitsigns').reset_hunk()
end, { desc = 'Reset hunk' })

map('n', 'gd', function()
  fzf.lsp_definitions { jump1 = true }
end, { desc = 'Go to definition' })
map('n', 'gD', function()
  fzf.lsp_references()
end, { desc = 'Find references' })
map('n', 'gt', vim.lsp.buf.type_definition, { desc = 'Type definition' })
map('n', 'gi', vim.lsp.buf.implementation, { desc = 'Go to implementation' })
map('n', '<leader>le', vim.diagnostic.open_float, { desc = 'LSP diagnostics at cursor' })
map('n', '<leader>la', vim.lsp.buf.code_action, { desc = 'LSP code action' })
map('n', '<leader>lp', float.peek_definition, { desc = 'Peek definition' })
map('n', '<leader>lf', function()
  fzf.lsp_finder()
end, { desc = 'LSP finder' })
map('n', '<leader>li', '<cmd>checkhealth vim.lsp<cr>', { desc = 'LSP info' })
map('n', ']d', function()
  vim.diagnostic.jump { count = 1 }
end, { desc = 'Next diagnostic' })
map('n', '[d', function()
  vim.diagnostic.jump { count = -1 }
end, { desc = 'Previous diagnostic' })
map('n', '<leader>ll', vim.lsp.codelens.run, { desc = 'Run code lens' })
map('n', '<leader>lo', '<cmd>Outline<cr>', { desc = 'Outline' })
map('n', '<leader>lI', function()
  fzf.lsp_incoming_calls()
end, { desc = 'Incoming calls' })
map('n', '<leader>lO', function()
  fzf.lsp_outgoing_calls()
end, { desc = 'Outgoing calls' })
map('n', '<Leader>lr', ':IncRename ', { desc = 'Incremental rename', silent = false })
map('n', '<leader>lF', function()
  require('conform').format { async = true }
end, { desc = 'Format buffer' })
map('n', '<Leader>lg', function()
  require('neogen').generate()
end, { desc = 'Generate documentation (neogen)' })
map('n', '<leader>lh', function()
  vim.notify(vim.inspect(vim.treesitter.get_captures_at_cursor(0)))
end, { desc = 'Get highlight at cursor' })
map('n', '<leader>ld', function()
  fzf.diagnostics_workspace()
end, { desc = 'Workspace diagnostics' })
map('n', '<leader>ls', function()
  fzf.lsp_document_symbols()
end, { desc = 'LSP symbols' })

map('n', '<leader>rr', float.rename_file, { desc = 'Rename file' })
map('n', '<leader>ns', float.toggle_scratch, { desc = 'Toggle scratch buffer' })
map('n', '<leader>T', float.toggle_terminal, { desc = 'Toggle terminal' })

map('n', 'zR', function()
  require('ufo').openAllFolds()
end, { desc = 'Open all folds' })
map('n', 'zM', function()
  require('ufo').closeAllFolds()
end, { desc = 'Close all folds' })
map('n', 'zK', function()
  local winid = require('ufo').peekFoldedLinesUnderCursor()
  if not winid then
    vim.lsp.buf.hover()
  end
end, { desc = 'Peek fold or hover' })
map('n', 'z1', function()
  require('ufo').closeFoldsWith(1)
end, { desc = 'Close folds with level 1' })
map('n', 'z2', function()
  require('ufo').closeFoldsWith(2)
end, { desc = 'Close folds with level 2' })
map('n', 'z3', function()
  require('ufo').closeFoldsWith(3)
end, { desc = 'Close folds with level 3' })
map('n', 'z4', function()
  require('ufo').closeFoldsWith(4)
end, { desc = 'Close folds with level 4' })
map('n', 'z5', function()
  require('ufo').closeFoldsWith(5)
end, { desc = 'Close folds with level 5' })
map('n', 'zz', 'za', { desc = 'Toggle fold' })

map({ 'n', 'o', 'x' }, 'S', function()
  require('flash').treesitter()
end, { desc = 'Flash treesitter' })
map('o', 'r', function()
  require('flash').remote()
end, { desc = 'Flash remote' })
map({ 'n', 'o', 'x' }, '<leader><leader>', function()
  require('flash').jump()
end, { desc = 'Flash jump' })

map('n', '<leader>?', function()
  require('which-key').show { global = false }
end, { desc = 'Buffer Local Keymaps (which-key)' })

map('n', '-', function()
  require('oil').open_float()
end, { desc = 'Open oil' })

map('n', '<leader>mm', '<cmd>Grapple tag<CR><cmd>lua vim.notify("Added to grapple", vim.log.levels.INFO)<CR>', { desc = 'Grapple tag' })
map('n', '<leader>md', '<cmd>Grapple untag<CR><cmd>lua vim.notify("Removed from grapple", vim.log.levels.INFO)<CR>', { desc = 'Grapple delete tag' })
map('n', '<leader>ml', '<cmd>Grapple open_tags<CR>', { desc = 'Grapple show' })
map('n', ']g', '<cmd>Grapple cycle_forward<CR><cmd>lua vim.notify("Grapple next", vim.log.levels.INFO)<CR>', { desc = 'Grapple next' })
map('n', '[g', '<cmd>Grapple cycle_backward<CR><cmd>lua vim.notify("Grapple prev", vim.log.levels.INFO)<CR>', { desc = 'Grapple prev' })
map('n', '<leader>m1', '<cmd>Grapple select index=1<CR>', { desc = 'Grapple select 1' })
map('n', '<leader>m2', '<cmd>Grapple select index=2<CR>', { desc = 'Grapple select 2' })
map('n', '<leader>m3', '<cmd>Grapple select index=3<CR>', { desc = 'Grapple select 3' })
map('n', '<leader>m4', '<cmd>Grapple select index=4<CR>', { desc = 'Grapple select 4' })

map('n', '<leader>xx', '<cmd>Trouble diagnostics toggle filter.buf=0 focus=true<CR>', { desc = 'Trouble diagnostics toggle (buffer)' })
map('n', '<leader>xX', '<cmd>Trouble diagnostics toggle focus=true<CR>', { desc = 'Trouble diagnostics toggle' })
map('n', '<leader>xl', '<cmd>Trouble lsp toggle focus=true win.position=bottom<cr>', { desc = 'Trouble LSP toggle' })
map('n', '<leader>xL', '<cmd>Trouble loclist<cr>', { desc = 'Trouble loclist' })
map('n', '<leader>xs', '<cmd>Trouble symbols toggle focus=true win.position=bottom<cr>', { desc = 'Trouble symbols toggle' })
map('n', '<leader>xq', '<cmd>Trouble qflist toggle<cr>', { desc = 'Trouble qflist toggle' })
map('n', '<leader>xt', '<cmd>Trouble todo toggle filter.buf=0 focus=true<cr>', { desc = 'Trouble todo toggle (buffer)' })
map('n', '<leader>xT', '<cmd>Trouble todo toggle focus=true<cr>', { desc = 'Trouble todo toggle' })
map('n', '<leader>xm', '<cmd>MarksListBuf<CR>', { desc = 'Quickfix marks (buffer)' })
map('n', '<leader>xM', '<cmd>MarksListAll<CR>', { desc = 'Quickfix marks (all)' })

map('n', '<leader>zz', '<cmd>ZenMode<cr>', { desc = 'Zen mode' })
map('n', '<leader>zt', '<cmd>Twilight<cr>', { desc = 'Zen mode twilight' })

map('n', 'gs', function()
  require('treesj').toggle()
end, { desc = 'Toggle treesj' })
map('n', 'go', '<cmd>Outline<CR>', { desc = 'Toggle Outline' })
map('n', '<leader>P', '<cmd>PasteImage<cr>', { desc = 'Paste image from clipboard' })

map('x', '<leader>re', ':Refactor extract ', { desc = 'Extract function', silent = false })
map('x', '<leader>rf', ':Refactor extract_to_file ', { desc = 'Extract function to file', silent = false })
map('x', '<leader>rv', ':Refactor extract_var ', { desc = 'Extract variable', silent = false })

map('n', 'gll', function()
  return require('timber.actions').insert_log { position = 'below', operator = true } .. '_'
end, { desc = 'Insert below log statement', expr = true })
map('n', 'gls', function()
  require('timber.actions').insert_log { templates = { before = 'default', after = 'default' }, position = 'surround' }
end, { desc = 'Insert surround log statement' })

map('n', '<leader>cc', '<cmd>ClaudeCode<cr>', { desc = 'Toggle Claude Code' })
map('v', '<leader>cc', '<cmd>ClaudeCodeSend<cr>', { desc = 'Send selection to Claude' })
map('n', '<leader>cb', '<cmd>ClaudeCodeAdd %<cr>', { desc = 'Add buffer to Claude' })
map('n', '<leader>ca', '<cmd>ClaudeCodeDiffAccept<cr>', { desc = 'Accept Claude diff' })
map('n', '<leader>cd', '<cmd>ClaudeCodeDiffDeny<cr>', { desc = 'Deny Claude diff' })

local ts_select = require 'nvim-treesitter-textobjects.select'
local select_keymaps = {
  ['af'] = '@function.outer',
  ['if'] = '@function.inner',
  ['ac'] = '@class.outer',
  ['ic'] = '@class.inner',
  ['al'] = '@loop.outer',
  ['il'] = '@loop.inner',
  ['as'] = '@conditional.outer',
  ['is'] = '@conditional.inner',
}
for key, query in pairs(select_keymaps) do
  map({ 'x', 'o' }, key, function()
    ts_select.select_textobject(query, 'textobjects')
  end, { desc = 'Select ' .. query })
end

local ts_move = require 'nvim-treesitter-textobjects.move'
local move_keymaps = {
  goto_next_start = {
    [']f'] = '@function.outer',
    [']c'] = '@class.outer',
    [']l'] = '@loop.outer',
    [']s'] = '@conditional.outer',
    [']p'] = '@parameter.outer',
    [']j'] = '@cellseparator',
  },
  goto_next_end = {
    [']F'] = '@function.outer',
    [']C'] = '@class.outer',
    [']L'] = '@loop.outer',
    [']S'] = '@conditional.outer',
    [']P'] = '@parameter.outer',
  },
  goto_previous_start = {
    ['[f'] = '@function.outer',
    ['[c'] = '@class.outer',
    ['[l'] = '@loop.outer',
    ['[s'] = '@conditional.outer',
    ['[p'] = '@parameter.outer',
    ['[j'] = '@cellseparator',
  },
  goto_previous_end = {
    ['[F'] = '@function.outer',
    ['[C'] = '@class.outer',
    ['[L'] = '@loop.outer',
    ['[S'] = '@conditional.outer',
    ['[P'] = '@parameter.outer',
  },
}
for fn, keymaps in pairs(move_keymaps) do
  for key, query in pairs(keymaps) do
    map({ 'n', 'x', 'o' }, key, function()
      ts_move[fn](query, 'textobjects')
    end, { desc = fn .. ' ' .. query })
  end
end

local ts_swap = require 'nvim-treesitter-textobjects.swap'
map('n', 'gpl', function()
  ts_swap.swap_next('@parameter.inner', 'textobjects')
end, { desc = 'Swap next parameter' })
map('n', 'gph', function()
  ts_swap.swap_previous('@parameter.inner', 'textobjects')
end, { desc = 'Swap previous parameter' })
