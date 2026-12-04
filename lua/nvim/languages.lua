vim.g.rustaceanvim = {
  server = {
    on_attach = function(_, bufnr)
      local map = function(lhs, cmd, desc)
        vim.keymap.set('n', lhs, '<cmd>RustLsp ' .. cmd .. '<cr>', { buffer = bufnr, desc = desc })
      end
      map('<leader>rR', 'runnables', 'Rust runnables')
      map('<leader>rt', 'testables', 'Rust testables')
      map('<leader>rd', 'debuggables', 'Rust debuggables')
      map('<leader>rm', 'expandMacro', 'Rust expand macro')
      map('<leader>re', 'explainError', 'Rust explain error')
      map('<leader>rc', 'openCargo', 'Open Cargo.toml')
    end,
    default_settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' },
        inlayHints = {
          bindingModeHints = { enable = false },
          chainingHints = { enable = true },
          closingBraceHints = { enable = true, minLines = 25 },
          closureReturnTypeHints = { enable = 'never' },
          lifetimeElisionHints = { enable = 'never', useParameterNames = false },
          maxLength = 25,
          parameterHints = { enable = true },
          reborrowHints = { enable = 'never' },
          renderColons = true,
          typeHints = { enable = true, hideClosureInitialization = false, hideNamedConstructor = false },
        },
      },
    },
  },
}

require('lze').load {
  {
    'neotest',
    on_require = 'neotest',
    load = function(name)
      vim.cmd.packadd(name)
      vim.cmd.packadd 'neotest-elixir'
    end,
    after = function()
      require('neotest').setup {
        adapters = {
          require 'neotest-elixir' {
            mix_task = 'test',
            post_process_command = function(cmd)
              return vim.list_extend({ 'env', 'MIX_ENV=test' }, cmd)
            end,
          },
        },
      }
    end,
  },
  {
    'crates.nvim',
    event = { { event = 'BufRead', pattern = 'Cargo.toml' } },
    after = function()
      require('crates').setup { lsp = { enabled = true, actions = true, completion = true, hover = true } }
    end,
  },
}

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'elixir', 'eelixir', 'heex', 'surface' },
  callback = function(args)
    vim.opt_local.spell = true
    vim.opt_local.spelllang = 'en_us'
    local map = function(lhs, cmd, desc)
      vim.keymap.set('n', lhs, cmd, { buffer = args.buf, desc = desc })
    end
    map('<leader>mc', '<cmd>terminal mix compile<cr>', 'Mix compile')
    map('<leader>mt', '<cmd>terminal mix test<cr>', 'Mix test')
    map('<leader>md', '<cmd>terminal mix deps.get<cr>', 'Mix deps.get')
    map('<leader>mf', '<cmd>terminal mix format<cr>', 'Mix format')
    map('<leader>tt', function()
      require('neotest').run.run()
    end, 'Run nearest test')
    map('<leader>tf', function()
      require('neotest').run.run(vim.api.nvim_buf_get_name(args.buf))
    end, 'Run file tests')
    map('<leader>ts', function()
      require('neotest').summary.toggle()
    end, 'Toggle test summary')
  end,
})
