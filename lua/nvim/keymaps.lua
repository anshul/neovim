local function map(mode, key, action, opts)
  vim.keymap.set(mode, key, action, vim.tbl_extend('force', { silent = true }, opts or {}))
end
local pickers = require 'nvim.pickers'
local tools = require 'nvim.tools'
local fzf = function(name, opts)
  return function()
    require('fzf-lua')[name](opts)
  end
end

map('n', '<Space>', '<Nop>')

map('n', '<Leader>wv', '<cmd>vsplit<CR>', { desc = 'Vertical split' })
map('n', '<Leader>ws', '<cmd>split<CR>', { desc = 'Horizontal split' })
map('n', '<Leader>wm', function()
  MiniMisc.zoom()
end, { desc = 'Window maximize toggle' })
map('n', '<C-Up>', '<cmd>resize +4<CR>', { desc = 'Increase window height' })
map('n', '<C-Down>', '<cmd>resize -4<CR>', { desc = 'Decrease window height' })
map('n', '<C-Left>', '<cmd>vertical resize +4<CR>', { desc = 'Increase window width' })
map('n', '<C-Right>', '<cmd>vertical resize -4<CR>', { desc = 'Decrease window width' })
map('n', '<Leader>w=', '<cmd>tabdo wincmd =<CR>', { desc = 'Window auto resize' })

map('n', '<Leader>uw', '<cmd>set wrap!<CR>', { desc = 'Toggle wrap' })
map('n', '<Leader>us', '<cmd>set spell!<CR>', { desc = 'Toggle spell check' })
map('n', '<Leader>uc', function()
  vim.lsp.inline_completion.enable(not vim.lsp.inline_completion.is_enabled())
end, { desc = 'Toggle Copilot suggestions' })

map('n', '[t', '<cmd>tabprevious<CR>', { desc = 'Previous tab' })
map('n', ']t', '<cmd>tabnext<CR>', { desc = 'Next tab' })
map('n', '<C-t>', '<cmd>tabnew<CR>', { desc = 'New tab' })
map('n', '[b', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', ']b', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<M-Left>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<M-Right>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<D-Left>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<D-Right>', '<cmd>bnext<CR>', { desc = 'Next buffer' })

map('n', '<C-n>', '<cmd>Obsidian quick_switch<CR>', { desc = 'Open notes' })
map('n', '<C-o>', fzf 'files', { desc = 'File finder' })
map('n', '<C-p>', pickers.git_files, { desc = 'Git finder' })
map('n', '<C-f>', fzf 'live_grep', { desc = 'Grep search' })
map('n', '<C-b>', fzf 'buffers', { desc = 'Buffer finder' })
map('n', '<C-d>', function()
  MiniBufremove.delete()
end, { desc = 'Close buffer' })
map('n', '<D-d>', function()
  MiniBufremove.delete()
end, { desc = 'Close buffer' })
map('n', '<C-x>', '<cmd>Trouble diagnostics toggle focus=true<cr>', { desc = 'Diagnostics list' })
map('n', '<C-s>', '<cmd>w<CR>', { desc = 'Save file' })

map('n', '<Leader>qb', function()
  MiniBufremove.delete()
end, { desc = 'Delete buffer' })
map('n', '<Leader>qB', function()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      MiniBufremove.delete(buf)
    end
  end
end, { desc = 'Delete all buffers' })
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

map('n', 'gd', vim.lsp.buf.definition, { desc = 'Goto definition' })
map('n', 'gD', vim.lsp.buf.references, { desc = 'Goto references' })
map('n', 'gt', vim.lsp.buf.type_definition, { desc = 'Goto type definition' })
map('n', 'gi', vim.lsp.buf.implementation, { desc = 'Goto implementation' })
map('n', ']d', function()
  vim.diagnostic.jump { count = 1, float = true }
end, { desc = 'Next diagnostic' })
map('n', '[d', function()
  vim.diagnostic.jump { count = -1, float = true }
end, { desc = 'Previous diagnostic' })
map('n', '<leader>le', vim.diagnostic.open_float, { desc = 'LSP diagnostics at cursor' })
map('n', '<leader>la', vim.lsp.buf.code_action, { desc = 'Code action' })
map('n', '<leader>lp', fzf 'lsp_definitions', { desc = 'Peek definition' })
map('n', '<leader>lf', fzf 'lsp_finder', { desc = 'LSP finder' })
map('n', '<leader>li', '<cmd>checkhealth vim.lsp<cr>', { desc = 'LSP info' })
map('n', '<leader>ll', vim.lsp.codelens.run, { desc = 'Run code lens' })
map('n', '<leader>lo', '<cmd>Outline<cr>', { desc = 'Outline' })
map('n', '<leader>lI', fzf 'lsp_incoming_calls', { desc = 'Incoming calls' })
map('n', '<leader>lO', fzf 'lsp_outgoing_calls', { desc = 'Outgoing calls' })
map('n', '<Leader>lr', ':IncRename ', { desc = 'Incremental rename', silent = false })
map('n', '<leader>lF', function()
  require('conform').format { async = true }
end, { desc = 'Format buffer using conform' })
map('n', '<leader>lh', function()
  vim.notify(vim.inspect(vim.treesitter.get_captures_at_cursor(0)))
end, { desc = 'Get highlight at cursor' })
map('n', '<leader>ld', fzf 'diagnostics_workspace', { desc = 'Diagnostics' })
map('n', '<leader>ls', fzf 'lsp_document_symbols', { desc = 'LSP symbols' })

map('n', '<leader>pl', '<cmd>PossessionLoadCwd<cr>', { desc = 'Possession Load' })
map('n', '<leader>ps', '<cmd>PossessionSave<cr>', { desc = 'Possession Save' })
map('n', '<leader>pr', '<cmd>PossessionRename<cr>', { desc = 'Possession Rename' })
map('n', '<leader>pq', '<cmd>PossessionClose<cr>', { desc = 'Possession Quit' })
map('n', '<leader>pd', '<cmd>PossessionDelete<cr>', { desc = 'Possession Delete' })
map('n', '<leader>pp', '<cmd>PossessionPick<cr>', { desc = 'Possession Pick' })

map('n', '<leader>o', pickers.git_files, { desc = 'Find git files' })
map('n', '<leader>b', fzf 'buffers', { desc = 'Find buffers' })
map('n', '<leader>ff', fzf 'files', { desc = 'Find files' })
map('n', '<leader>fb', fzf 'buffers', { desc = 'Find buffers' })
map('n', '<leader>fg', fzf 'git_files', { desc = 'Find git files' })
map('n', '<leader>fp', pickers.projects, { desc = 'Find projects' })
map('n', '<leader>fj', fzf 'jumps', { desc = 'Jumplist' })
map('n', '<leader>fm', fzf 'marks', { desc = 'Marks' })

map('n', '<leader>gL', fzf 'git_commits', { desc = 'Git Log' })
map('n', '<leader>gf', fzf 'git_bcommits', { desc = 'Git log file' })
map('n', '<leader>gl', function()
  tools.float_term { 'lazygit' }
end, { desc = 'LazyGit' })
map('n', '<leader>go', tools.git_browse, { desc = 'Git browse' })

map('n', '<leader>sg', fzf 'live_grep', { desc = 'Grep search (all)' })
map('n', '<leader>sf', fzf 'blines', { desc = 'Grep search (current file)' })
map('n', '<leader>sb', fzf 'lines', { desc = 'Grep search (buffers)' })
map('n', '<leader>st', '<cmd>TodoFzfLua<cr>', { desc = 'Find todos' })

map('n', '<leader>tc', fzf 'command_history', { desc = 'Search command history' })
map('n', '<leader>tr', fzf 'registers', { desc = 'Search registers' })
map('n', '<leader>tu', fzf 'undotree', { desc = 'Undo tree' })
map('n', '<leader>th', fzf 'helptags', { desc = 'Search help' })
map('n', '<leader>tH', fzf 'highlights', { desc = 'Search highlights' })
map('n', '<leader>tk', fzf 'keymaps', { desc = 'Search keymaps' })
map('n', '<leader>ti', tools.icons, { desc = 'Search icons' })

map('n', '<leader>xx', '<cmd>Trouble diagnostics toggle filter.buf=0 focus=true<CR>', { desc = 'Trouble diagnostics (buffer)' })
map('n', '<leader>xX', '<cmd>Trouble diagnostics toggle focus=true<CR>', { desc = 'Trouble diagnostics' })
map('n', '<leader>xl', '<cmd>Trouble lsp toggle focus=true win.position=bottom<cr>', { desc = 'Trouble LSP' })
map('n', '<leader>xL', '<cmd>Trouble loclist<cr>', { desc = 'Trouble loclist' })
map('n', '<leader>xs', '<cmd>Trouble symbols toggle focus=true win.position=bottom<cr>', { desc = 'Trouble symbols' })
map('n', '<leader>xq', '<cmd>Trouble qflist toggle<cr>', { desc = 'Trouble qflist' })
map('n', '<leader>xt', '<cmd>Trouble todo toggle filter.buf=0 focus=true<cr>', { desc = 'Trouble todo (buffer)' })
map('n', '<leader>xT', '<cmd>Trouble todo toggle focus=true<cr>', { desc = 'Trouble todo' })
map('n', '<leader>xm', '<cmd>MarksListBuf<CR>', { desc = 'Quickfix marks (buffer)' })
map('n', '<leader>xM', '<cmd>MarksListAll<CR>', { desc = 'Quickfix marks (all)' })

map('n', '<leader>nn', '<cmd>Obsidian new<cr>', { desc = 'Obsidian new note' })
map('n', '<leader>nf', '<cmd>Obsidian quick_switch<cr>', { desc = 'Obsidian quick switch' })
map('n', '<leader>nd', '<cmd>Obsidian today<cr>', { desc = 'Obsidian today' })
map('n', '<leader>nt', '<cmd>Obsidian template<cr>', { desc = 'Obsidian template' })
map('v', '<leader>nk', '<cmd>Obsidian link<cr>', { desc = 'Obsidian link' })
map('n', '<leader>nb', '<cmd>Obsidian backlinks<cr>', { desc = 'Obsidian backlinks' })
map('n', '<leader>nl', '<cmd>Obsidian links<cr>', { desc = 'Obsidian links' })
map('n', '<leader>nr', '<cmd>Obsidian rename<cr>', { desc = 'Obsidian rename' })
map('n', '<leader>no', '<cmd>Obsidian toc<cr>', { desc = 'Obsidian table of contents' })
map('n', '<leader>ns', tools.scratch, { desc = 'Scratch buffer' })

map('n', '<leader>rr', tools.rename_file, { desc = 'Rename file' })
for lhs, kinds in pairs {
  ['<leader>re'] = { 'refactor.extract.function' },
  ['<leader>rf'] = { 'refactor.move' },
  ['<leader>rv'] = { 'refactor.extract.variable', 'refactor.extract.constant' },
} do
  map('x', lhs, function()
    vim.lsp.buf.code_action { context = { only = kinds, diagnostics = {} } }
  end, { desc = 'LSP ' .. kinds[1] })
end
map('n', '<leader>T', tools.toggle_term, { desc = 'Toggle terminal' })
map('n', '<leader>/', function()
  require('oil').open_float(vim.fn.expand '%:p:h')
end, { desc = 'Browse current file directory' })
map({ 'n', 'x' }, '<leader>ii', function()
  vim.g.miniindentscope_disable = not vim.g.miniindentscope_disable
  if vim.g.miniindentscope_disable then
    MiniIndentscope.undraw()
  else
    MiniIndentscope.draw()
  end
end, { desc = 'Toggle indent scope' })
