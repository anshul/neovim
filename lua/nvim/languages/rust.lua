vim.g.rustaceanvim = {
  server = {
    auto_attach = function()
      return vim.fn.executable 'rust-analyzer' == 1
    end,
    on_attach = function(_, bufnr)
      local opts = { buffer = bufnr, silent = true }
      vim.keymap.set('n', '<leader>la', function()
        vim.cmd.RustLsp 'codeAction'
      end, vim.tbl_extend('force', opts, { desc = 'Rust code action' }))
      vim.keymap.set('n', 'K', function()
        vim.cmd.RustLsp { 'hover', 'actions' }
      end, vim.tbl_extend('force', opts, { desc = 'Rust hover actions' }))
      vim.keymap.set('n', '<leader>ru', function()
        vim.cmd.RustLsp 'runnables'
      end, vim.tbl_extend('force', opts, { desc = 'Rust runnables' }))
      vim.keymap.set('n', '<leader>rt', function()
        vim.cmd.RustLsp 'testables'
      end, vim.tbl_extend('force', opts, { desc = 'Rust testables' }))
      vim.keymap.set('n', '<leader>rm', function()
        vim.cmd.RustLsp 'expandMacro'
      end, vim.tbl_extend('force', opts, { desc = 'Rust expand macro' }))
      vim.keymap.set('n', '<leader>rd', function()
        vim.cmd.RustLsp 'debuggables'
      end, vim.tbl_extend('force', opts, { desc = 'Rust debuggables' }))
      vim.keymap.set('n', '<leader>rE', function()
        vim.cmd.RustLsp 'explainError'
      end, vim.tbl_extend('force', opts, { desc = 'Rust explain error' }))
      vim.keymap.set('n', '<leader>rc', function()
        vim.cmd.RustLsp 'openCargo'
      end, vim.tbl_extend('force', opts, { desc = 'Open Cargo.toml' }))
      vim.keymap.set('n', '<leader>rp', function()
        vim.cmd.RustLsp 'parentModule'
      end, vim.tbl_extend('force', opts, { desc = 'Parent module' }))
    end,
    default_settings = {
      ['rust-analyzer'] = {
        cargo = { features = 'all' },
        checkOnSave = true,
        check = {
          command = 'clippy',
          features = 'all',
        },
        procMacro = { enable = true },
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

require('crates').setup {
  popup = {
    autofocus = true,
    hide_on_select = true,
    copy_register = '"',
    style = 'minimal',
    border = 'rounded',
    show_version_date = false,
    show_dependency_version = true,
    max_height = 30,
    min_width = 20,
    padding = 1,
  },
  lsp = {
    enabled = true,
    actions = true,
    completion = true,
    hover = true,
  },
}
