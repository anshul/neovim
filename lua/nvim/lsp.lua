local nixpkgs = require(vim.g.nix_info_plugin_name)(nil, 'info', 'nixpkgs')

local function bundles_ruby_lsp(root)
  for _, name in ipairs { 'Gemfile.lock', 'Gemfile' } do
    local file = io.open(root .. '/' .. name)
    if file then
      local found = file:read('*a'):find('ruby-lsp', 1, true)
      file:close()
      return found ~= nil
    end
  end
  return false
end

local servers = {
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        signatureHelp = { enabled = true },
        diagnostics = { globals = { 'vim' }, disable = { 'missing-fields' } },
        telemetry = { enabled = false },
      },
    },
  },
  nixd = {
    settings = {
      nixd = { nixpkgs = { expr = ('import %q {}'):format(nixpkgs) } },
    },
  },
  expert = {},
  ruby_lsp = {
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, { 'Gemfile', '.git' })
      if root and (bundles_ruby_lsp(root) or vim.fn.executable 'ruby-lsp' == 1) then
        on_dir(root)
      end
    end,
    cmd = function(dispatchers, config)
      local cmd = bundles_ruby_lsp(config.root_dir) and { 'bundle', 'exec', 'ruby-lsp' } or { 'ruby-lsp' }
      return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.cmd_cwd or config.root_dir })
    end,
  },
  vtsls = {},
  eslint = {},
  basedpyright = { settings = { basedpyright = { analysis = { typeCheckingMode = 'standard' } } } },
  ruff = {},
  gopls = {},
  astro = {},
  svelte = {},
  tailwindcss = {},
  cssls = {},
  html = {},
  jsonls = {},
  bashls = {},
  dockerls = {},
  harper_ls = { filetypes = { 'markdown', 'gitcommit', 'typst', 'html', 'text' } },
  markdown_oxide = {
    capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = false } } },
  },
  texlab = {},
  tinymist = {},
  copilot = {},
}

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities({}, true),
})

local requires = { gopls = 'go' }
for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  if not requires[name] or vim.fn.executable(requires[name]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.lsp.inline_completion.enable()

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'expert' then
      vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = args.buf, desc = 'Find references' })
    end
    vim.api.nvim_buf_create_user_command(args.buf, 'Format', function()
      require('conform').format { async = true }
    end, { desc = 'Format current buffer using conform' })
  end,
})

local prettier = { 'biome', 'prettierd', stop_after_first = true }
require('conform').setup {
  format_on_save = { timeout_ms = 500, lsp_format = 'fallback' },
  formatters = { biome = { require_cwd = true } },
  formatters_by_ft = {
    lua = { 'stylua' },
    nix = { 'alejandra' },
    sh = { 'shfmt' },
    go = { 'gofumpt' },
    rust = { 'rustfmt' },
    python = { 'ruff_organize_imports', 'ruff_format' },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    json = prettier,
    css = prettier,
    svelte = { 'prettierd' },
    scss = { 'prettierd' },
    less = { 'prettierd' },
    html = { 'prettierd' },
    yaml = { 'yamlfix', 'prettierd' },
    markdown = { 'prettierd' },
    typst = { 'typstyle' },
    kdl = { 'kdlfmt' },
    elixir = { 'mix' },
    heex = { 'mix' },
    ruby = { lsp_format = 'prefer' },
    eruby = { lsp_format = 'prefer' },
    ['_'] = { 'trim_newlines', 'trim_whitespace' },
  },
}

require('lint').linters_by_ft = {
  rst = { 'rstcheck', 'vale' },
  nix = { 'nix' },
  css = { 'stylelint' },
  scss = { 'stylelint' },
  dockerfile = { 'hadolint' },
  elixir = vim.fn.executable 'mix' == 1 and { 'credo' } or nil,
}
vim.api.nvim_create_autocmd('BufWritePost', {
  callback = function()
    require('lint').try_lint()
  end,
})
return servers
