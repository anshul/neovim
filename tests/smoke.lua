local dir = assert(os.getenv 'SMOKE_DIR', 'SMOKE_DIR not set')
local failures = {}
local function fail(msg)
  table.insert(failures, msg)
end

for name in pairs(require 'nvim.lsp') do
  vim.lsp.enable(name, false)
end

for _, name in ipairs(vim.fn.readdir(dir)) do
  vim.cmd.edit(vim.fn.fnameescape(dir .. '/' .. name))
  local buf = vim.api.nvim_get_current_buf()
  vim.wait(50)
  if not vim.treesitter.highlighter.active[buf] then
    fail('no treesitter highlighting for ' .. name)
  end
end

for _, lhs in ipairs { '<C-o>', '<C-f>', '<C-p>', '<C-b>', '<C-d>', '<C-x>', '<C-t>', 'zK', 'zR', 'zM', 'z1', 'S', '-', 'gd', 'gs', 'go' } do
  if vim.fn.maparg(lhs, 'n') == '' then
    fail('missing normal keymap ' .. lhs)
  end
end
if vim.fn.maparg('<Tab>', 'i') == '' then
  fail 'missing insert <Tab> for Copilot'
end

local lazy = {
  'trouble.nvim',
  'treesj',
  'outline.nvim',
  'img-clip.nvim',
  'neogen',
  'zen-mode.nvim',
  'twilight.nvim',
  'grug-far.nvim',
  'ssr.nvim',
  'codediff.nvim',
  'neogit',
  'octo.nvim',
  'iron.nvim',
  'nvim-dap',
  'obsidian.nvim',
  'render-markdown.nvim',
  'claudecode.nvim',
  'timber-nvim',
  'crates.nvim',
  'neotest',
  'lazydev.nvim',
}
local lze = require 'lze'
for _, name in ipairs(lazy) do
  if lze.state(name) == nil then
    fail('lazy spec not registered: ' .. name)
  end
end
lze.trigger_load(lazy)
vim.wait(200)

if vim.v.errmsg ~= '' then
  fail('errmsg: ' .. vim.v.errmsg)
end
local log = io.open(vim.fn.stdpath 'state' .. '/notify.log')
if log then
  for line in log:lines() do
    if line:find ' ERROR: ' then
      fail(line)
    end
  end
  log:close()
end

if #failures > 0 then
  io.stderr:write(table.concat(failures, '\n') .. '\n')
  vim.cmd 'cquit 1'
end
print 'smoke ok'
vim.cmd 'qa!'
