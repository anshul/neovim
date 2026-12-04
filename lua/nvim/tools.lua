require 'nvim.pickers'

require('possession').setup {
  autosave = { current = true },
  autoload = false,
  plugins = { delete_hidden_buffers = false },
}

local M = {}

function M.float_term(cmd)
  local buf = vim.api.nvim_create_buf(false, true)
  local width, height = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.9)
  vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
  })
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
    end,
  })
  vim.cmd.startinsert()
end

local term_buf
function M.toggle_term()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == term_buf then
      vim.api.nvim_win_close(win, false)
      return
    end
  end
  vim.cmd 'botright split | resize 15'
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) and vim.fn.jobwait({ vim.bo[term_buf].channel }, 0)[1] == -1 then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
  vim.cmd.startinsert()
end

function M.git_browse()
  local file = vim.fn.expand '%:.'
  local target = file ~= '' and ('%s:%d'):format(file, vim.fn.line '.') or nil
  vim.system({ 'gh', 'browse', target }, { text = true }, function(result)
    if result.code ~= 0 then
      vim.schedule(function()
        vim.notify(result.stderr, vim.log.levels.ERROR)
      end)
    end
  end)
end

function M.rename_file()
  local buf = vim.api.nvim_get_current_buf()
  local old = vim.api.nvim_buf_get_name(buf)
  vim.ui.input({ prompt = 'New name: ', default = old, completion = 'file' }, function(new)
    if not new or new == '' then
      return
    end
    new = vim.fn.fnamemodify(new, ':p')
    if new == old then
      return
    end
    if vim.uv.fs_stat(new) or vim.fn.bufexists(new) == 1 then
      vim.notify('Already exists: ' .. new, vim.log.levels.ERROR)
      return
    end
    local params = { files = { { oldUri = vim.uri_from_fname(old), newUri = vim.uri_from_fname(new) } } }
    local clients = vim.lsp.get_clients { bufnr = buf }
    for _, client in ipairs(clients) do
      if client:supports_method 'workspace/willRenameFiles' then
        local response = client:request_sync('workspace/willRenameFiles', params, 2000, buf)
        if response and response.result then
          vim.lsp.util.apply_workspace_edit(response.result, client.offset_encoding)
        end
      end
    end
    vim.api.nvim_buf_call(buf, function()
      vim.cmd 'silent write'
    end)
    vim.fn.mkdir(vim.fs.dirname(new), 'p')
    local ok, err = vim.uv.fs_rename(old, new)
    if not ok then
      vim.notify('Rename failed: ' .. err, vim.log.levels.ERROR)
      return
    end
    vim.cmd.edit(vim.fn.fnameescape(new))
    vim.api.nvim_buf_delete(buf, { force = true })
    for _, client in ipairs(clients) do
      if client:supports_method 'workspace/didRenameFiles' then
        client:notify('workspace/didRenameFiles', params)
      end
    end
  end)
end

function M.scratch()
  local dir = vim.fn.stdpath 'data' .. '/scratch'
  vim.fn.mkdir(dir, 'p')
  local files = vim.fn.readdir(dir)
  table.sort(files, function(a, b)
    return a > b
  end)
  table.insert(files, 1, '[new]')
  require('fzf-lua').fzf_exec(files, {
    prompt = 'Scratch> ',
    actions = {
      default = function(selected)
        if not selected[1] then
          return
        end
        local name = selected[1] == '[new]' and os.date '%Y-%m-%d-%H%M%S.md' or selected[1]
        vim.cmd('botright split ' .. vim.fn.fnameescape(dir .. '/' .. name))
        vim.api.nvim_create_autocmd({ 'BufHidden', 'BufLeave' }, {
          buffer = 0,
          command = 'silent! update',
        })
      end,
    },
  })
end

function M.icons()
  local items = {}
  for _, category in ipairs { 'default', 'directory', 'extension', 'file', 'filetype', 'lsp', 'os' } do
    for _, name in ipairs(MiniIcons.list(category)) do
      table.insert(items, MiniIcons.get(category, name) .. ' ' .. category .. ': ' .. name)
    end
  end
  require('fzf-lua').fzf_exec(items, {
    prompt = 'Icons> ',
    actions = {
      default = function(selected)
        if not selected[1] then
          return
        end
        vim.api.nvim_put({ vim.fn.strcharpart(selected[1], 0, 1) }, 'c', true, true)
      end,
    },
  })
end

require('lze').load {
  {
    'trouble.nvim',
    cmd = { 'Trouble' },
    after = function()
      require('trouble').setup { keys = { o = 'jump', ['<cr>'] = 'jump_close' } }
    end,
  },
  {
    'treesj',
    keys = { { 'gs', '<cmd>lua require("treesj").toggle()<CR>', desc = 'Toggle treesj' } },
    after = function()
      require('treesj').setup { use_default_keymaps = false }
    end,
  },
  {
    'outline.nvim',
    cmd = { 'Outline', 'OutlineOpen' },
    keys = { { 'go', '<cmd>Outline<CR>', desc = 'Toggle Outline' } },
    after = function()
      require('outline').setup {
        symbols = { filter = { default = { 'String', 'Variable', exclude = true } } },
        keymaps = { goto_location = 'e', peek_location = '<Cr>', fold = 'h', unfold = 'l', fold_toggle = 'o' },
      }
    end,
  },
  {
    'img-clip.nvim',
    cmd = { 'PasteImage' },
    keys = { { '<leader>P', '<cmd>PasteImage<cr>', desc = 'Paste image from clipboard' } },
    after = function()
      require('img-clip').setup { show_dir_path_in_prompt = true }
    end,
  },
  {
    'neogen',
    cmd = { 'Neogen' },
    keys = {
      { '<leader>lg', '<cmd>lua require("neogen").generate()<CR>', desc = 'Generate documentation (neogen)' },
    },
    after = function()
      require('neogen').setup {
        snippet_engine = 'nvim',
        languages = {
          python = { template = { annotation_convention = 'numpydoc' } },
          typescript = { template = { annotation_convention = 'tsdoc' } },
          typescriptreact = { template = { annotation_convention = 'tsdoc' } },
        },
      }
    end,
  },
  {
    'zen-mode.nvim',
    cmd = { 'ZenMode' },
    keys = { { '<leader>zz', '<cmd>ZenMode<cr>', desc = 'Zen mode' } },
    after = function()
      require('zen-mode').setup { plugins = { twilight = { enabled = false } }, window = { backdrop = 1 } }
    end,
  },
  {
    'twilight.nvim',
    cmd = { 'Twilight' },
    keys = { { '<leader>zt', '<cmd>Twilight<cr>', desc = 'Zen mode twilight' } },
  },
  {
    'grug-far.nvim',
    cmd = { 'GrugFar' },
    keys = { { '<leader>sr', '<cmd>GrugFar<CR>', desc = 'GrugFar replace' } },
    after = function()
      require('grug-far').setup {}
    end,
  },
  {
    'ssr.nvim',
    keys = {
      { '<leader>sR', '<cmd>lua require("ssr").open()<CR>', mode = { 'n', 'x' }, desc = 'SSR (structured) replace' },
    },
    after = function()
      require('ssr').setup {}
    end,
  },
  {
    'iron.nvim',
    cmd = { 'IronRepl', 'IronSend', 'IronRestart', 'IronHide' },
    keys = {
      { '<leader>ir', '<cmd>IronRepl<cr>', desc = 'Iron REPL' },
      { '<leader>ih', '<cmd>IronHide<cr>', desc = 'Iron Hide' },
    },
    after = function()
      local common = require 'iron.fts.common'
      require('iron.core').setup {
        config = {
          scratch_repl = true,
          repl_definition = {
            sh = { command = { 'zsh' } },
            python = { command = { 'ipython', '--no-autoindent' }, format = common.bracketed_paste_python },
            elixir = { command = { 'iex' } },
            ruby = { command = { 'irb' } },
          },
          repl_open_cmd = require('iron.view').bottom(20),
        },
        keymaps = {
          visual_send = '<space>ix',
          send_file = '<space>if',
          send_line = '<space>il',
          cr = '<space>i<cr>',
          interrupt = '<space>i<space>',
          exit = '<space>iq',
          clear = '<space>ic',
          restart_repl = '<space>iR',
        },
      }
    end,
  },
  {
    'nvim-dap',
    keys = {
      { '<leader>db', "<cmd>lua require'dap'.toggle_breakpoint()<cr>", desc = 'DAP toggle breakpoint' },
      { '<leader>dc', "<cmd>lua require'dap'.continue()<cr>", desc = 'DAP continue' },
      { '<leader>do', "<cmd>lua require'dapui'.toggle()<cr>", desc = 'DAP toggle UI' },
    },
    on_require = { 'dap', 'dapui' },
    load = function(name)
      for _, plugin in ipairs { name, 'nvim-nio', 'nvim-dap-ui', 'nvim-dap-virtual-text', 'nvim-dap-python' } do
        vim.cmd.packadd(plugin)
      end
    end,
    after = function()
      local dap, dapui = require 'dap', require 'dapui'
      dap.listeners.after.event_initialized.dapui_config = dapui.open
      dap.listeners.before.event_terminated.dapui_config = dapui.close
      dap.listeners.before.event_exited.dapui_config = dapui.close
      dapui.setup {}
      require('nvim-dap-virtual-text').setup { enabled = true }
      local dap_python = require 'dap-python'
      dap_python.setup 'debugpy-adapter'
      dap_python.resolve_python = function()
        local venv = vim.fs.find({ '.venv', 'venv' }, { upward = true, type = 'directory', path = vim.fn.expand '%:p:h' })[1]
        local python = venv and venv .. '/bin/python' or vim.fn.exepath 'python3'
        return vim.fn.executable(python) == 1 and python or nil
      end
      vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DapBreakpoint' })
      vim.fn.sign_define('DapBreakpointCondition', { text = '●', texthl = 'DapBreakpointCondition' })
      vim.fn.sign_define('DapLogPoint', { text = '◆', texthl = 'DapLogPoint' })
    end,
  },
  {
    'obsidian.nvim',
    cmd = { 'Obsidian' },
    event = { { event = { 'BufReadPre', 'BufNewFile' }, pattern = vim.fn.expand '~/Documents/Obsidian' .. '/*' } },
    after = function()
      vim.fn.mkdir(vim.fn.expand '~/Documents/Obsidian', 'p')
      require('obsidian').setup {
        legacy_commands = false,
        frontmatter = { enabled = false },
        workspaces = { { name = 'Obsidian', path = '~/Documents/Obsidian' } },
        new_notes_location = 'notes_subdir',
        link = { style = 'wiki' },
        note_id_func = function(title)
          return (title and title ~= '') and title or os.date '%Y-%m-%d'
        end,
        daily_notes = {
          folder = 'Calendar/Notes/Daily',
          date_format = '%Y-%m-%d',
          template = 'Templates/Daily template.md',
        },
        templates = { folder = 'Templates', date_format = '%Y-%m-%d', time_format = '%H:%M', substitutions = {} },
        picker = { name = 'fzf-lua' },
        ui = { enable = false },
        attachments = { folder = 'Atlas/Utilities/Attachments' },
      }
    end,
  },
  {
    'render-markdown.nvim',
    ft = { 'markdown', 'quarto' },
    after = function()
      require('render-markdown').setup {
        preset = 'obsidian',
        ignore = function(buf)
          return vim.b[buf].large_file
        end,
        heading = {
          icons = { ' ', ' ', ' ', ' ', ' ', ' ' },
          position = 'inline',
          width = 'block',
          left_pad = 2,
          right_pad = 2,
          min_width = 80,
          border = true,
          border_virtual = true,
        },
        completions = { blink = { enabled = true } },
        indent = { enabled = false },
        code = { width = 'block', position = 'left', right_pad = 5, border = 'thick', min_width = 80 },
        bullet = { icons = { '◉', '●', '○', '◈', '◆', '◇' } },
        dash = { width = 100 },
        pipe_table = { preset = 'round', alignment_indicator = '┅' },
        checkbox = { checked = { scope_highlight = '@markup.strikethrough' } },
        file_types = { 'markdown', 'quarto' },
      }
    end,
  },
  {
    'claudecode.nvim',
    cmd = { 'ClaudeCode', 'ClaudeCodeSend', 'ClaudeCodeAdd', 'ClaudeCodeDiffAccept', 'ClaudeCodeDiffDeny' },
    keys = {
      { '<leader>cc', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude Code' },
      { '<leader>cc', '<cmd>ClaudeCodeSend<cr>', mode = 'v', desc = 'Send selection to Claude' },
      { '<leader>ci', '<cmd>ClaudeCodeAdd %<cr>', desc = 'Add file to Claude' },
      { '<leader>ca', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Accept Claude diff' },
      { '<leader>cx', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Reject Claude diff' },
    },
    after = function()
      require('claudecode').setup { log_level = 'warn', terminal = { provider = 'native' } }
    end,
  },
  {
    'timber-nvim',
    keys = {
      {
        'gll',
        function()
          return require('timber.actions').insert_log { position = 'below', operator = true } .. '_'
        end,
        expr = true,
        desc = 'Insert below log statements the current line',
      },
      {
        'gls',
        function()
          require('timber.actions').insert_log {
            templates = { before = 'default', after = 'default' },
            position = 'surround',
          }
        end,
        desc = 'Insert surround log statements below the current line',
      },
    },
    after = function()
      require('timber').setup {}
    end,
  },
}

return M
