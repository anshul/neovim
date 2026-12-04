local fzf = require 'fzf-lua'

fzf.setup {
  winopts = { height = 0.8, width = 0.8, backdrop = 100, preview = { horizontal = 'right:50%' } },
  files = { cwd_prompt = false },
}
fzf.register_ui_select()

local M = {}

function M.git_files()
  fzf.git_files { cmd = 'git ls-files --exclude-standard --cached --others' }
end

function M.projects()
  local seen, roots = {}, {}
  for _, file in ipairs(vim.v.oldfiles) do
    local root = vim.fs.root(file, '.git')
    if root and not seen[root] then
      seen[root] = true
      table.insert(roots, root)
    end
  end
  fzf.fzf_exec(roots, {
    prompt = 'Projects> ',
    actions = {
      default = function(selected)
        if not selected[1] then
          return
        end
        vim.cmd.tcd(selected[1])
        fzf.files()
      end,
    },
  })
end

return M
