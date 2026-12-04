require('lze').load {
  {
    'nvim-dap',
    cmd = { 'DapContinue', 'DapToggleBreakpoint' },
    keys = {
      {
        '<leader>db',
        function()
          require('dap').toggle_breakpoint()
        end,
        desc = 'DAP toggle breakpoint',
      },
      {
        '<leader>dc',
        function()
          require('dap').continue()
        end,
        desc = 'DAP continue',
      },
      {
        '<leader>do',
        function()
          require('dapui').toggle()
        end,
        desc = 'DAP toggle UI',
      },
    },
    load = function(name)
      vim.cmd.packadd(name)
      vim.cmd.packadd 'nvim-dap-ui'
      vim.cmd.packadd 'nvim-dap-python'
      vim.cmd.packadd 'nvim-dap-virtual-text'
    end,
    after = function()
      local dap = require 'dap'
      local dapui = require 'dapui'

      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_terminated['dapui_config'] = dapui.close
      dap.listeners.before.event_exited['dapui_config'] = dapui.close

      dapui.setup {
        icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
        controls = {
          icons = {
            pause = '⏸',
            play = '▶',
            step_into = '⏎',
            step_over = '⏭',
            step_out = '⏮',
            step_back = 'b',
            run_last = '▶▶',
            terminate = '⏹',
            disconnect = '⏏',
          },
        },
      }

      require('nvim-dap-virtual-text').setup {
        enabled = true,
      }

      require('dap-python').setup 'python3'

      vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DapBreakpoint', linehl = '', numhl = '' })
      vim.fn.sign_define('DapBreakpointCondition', { text = '●', texthl = 'DapBreakpointCondition', linehl = '', numhl = '' })
      vim.fn.sign_define('DapLogPoint', { text = '◆', texthl = 'DapLogPoint', linehl = '', numhl = '' })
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
        integrations = {
          diffview = false,
          fzf_lua = true,
        },
      }
    end,
  },
  {
    'octo.nvim',
    cmd = { 'Octo' },
    after = function()
      require('octo').setup {
        picker = 'fzf-lua',
        suppress_missing_scope = { projects_v2 = true },
      }
    end,
  },
  {
    'obsidian.nvim',
    cmd = { 'Obsidian' },
    keys = {
      { '<C-n>', '<cmd>Obsidian quick_switch<cr>', desc = 'Open notes' },
      { '<leader>nn', '<cmd>Obsidian new<cr>', desc = 'Obsidian new note' },
      { '<leader>nf', '<cmd>Obsidian quick_switch<cr>', desc = 'Obsidian quick switch' },
      { '<leader>nd', '<cmd>Obsidian today<cr>', desc = 'Obsidian today' },
      { '<leader>nt', '<cmd>Obsidian template<cr>', desc = 'Obsidian template' },
      { '<leader>nk', '<cmd>Obsidian link<cr>', mode = 'v', desc = 'Obsidian link' },
      { '<leader>nb', '<cmd>Obsidian backlinks<cr>', desc = 'Obsidian backlinks' },
      { '<leader>nl', '<cmd>Obsidian links<cr>', desc = 'Obsidian links' },
      { '<leader>nr', '<cmd>Obsidian rename<cr>', desc = 'Obsidian rename' },
      { '<leader>no', '<cmd>Obsidian toc<cr>', desc = 'Obsidian table of contents' },
    },
    after = function()
      local obsidian_path = vim.fn.expand '~/Documents/Obsidian'
      if vim.fn.isdirectory(obsidian_path) == 0 then
        vim.fn.mkdir(obsidian_path, 'p')
      end

      require('obsidian').setup {
        legacy_commands = false,
        frontmatter = { enabled = false },
        workspaces = {
          {
            name = 'Obsidian',
            path = '~/Documents/Obsidian',
          },
        },
        new_notes_location = 'notes_subdir',
        link = { style = 'wiki' },
        note_id_func = function(title)
          if title and title ~= '' then
            return title
          else
            return os.date '%Y-%m-%d'
          end
        end,
        daily_notes = {
          folder = 'Calendar/Notes/Daily',
          date_format = '%Y-%m-%d',
          template = 'Templates/Daily template.md',
        },
        templates = {
          folder = 'Templates',
          date_format = '%Y-%m-%d',
          time_format = '%H:%M',
          substitutions = {},
        },
        picker = { name = 'fzf-lua' },
        ui = { enable = false },
        attachments = {
          folder = 'Atlas/Utilities/Attachments',
        },
      }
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
      local iron = require 'iron.core'
      local view = require 'iron.view'
      local common = require 'iron.fts.common'

      iron.setup {
        config = {
          scratch_repl = true,
          repl_definition = {
            sh = { command = { 'zsh' } },
            python = {
              command = { 'ipython', '--no-autoindent' },
              format = common.bracketed_paste_python,
            },
            elixir = { command = { 'iex' } },
          },
          repl_open_cmd = view.bottom(20),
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
    'grug-far.nvim',
    cmd = { 'GrugFar' },
    keys = {
      { '<leader>sr', '<cmd>GrugFar<cr>', desc = 'GrugFar replace' },
    },
    after = function()
      require('grug-far').setup {}
    end,
  },
}
