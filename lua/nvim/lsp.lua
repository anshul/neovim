local ok, nix_info = pcall(require, vim.g.nix_info_plugin_name or 'nix-info')
local nixpkgs = ok and nix_info(nil, 'info', 'nixpkgs') or nil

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
      nixd = { nixpkgs = { expr = nixpkgs and ('import %q {}'):format(nixpkgs) or 'import <nixpkgs> {}' } },
    },
  },
  expert = {},
  ruby_lsp = {
    cmd = function(dispatchers, config)
      local root = config and config.root_dir
      local lock = root and io.open(root .. '/Gemfile.lock')
      local bundled = lock and lock:read('*a'):find('ruby-lsp', 1, true)
      if lock then
        lock:close()
      end
      local cmd = (bundled or vim.fn.executable 'ruby-lsp' == 0) and { 'bundle', 'exec', 'ruby-lsp' } or { 'ruby-lsp' }
      return vim.lsp.rpc.start(cmd, dispatchers, config and config.root_dir and { cwd = config.cmd_cwd or config.root_dir })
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

local requires = { ruby_lsp = { 'ruby-lsp', 'bundle' }, gopls = { 'go' } }
for name, config in pairs(servers) do
  if next(config) then
    vim.lsp.config(name, config)
  end
  local found = not requires[name]
  for _, bin in ipairs(requires[name] or {}) do
    found = found or vim.fn.executable(bin) == 1
  end
  if found then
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
  elixir = { 'credo' },
}
vim.api.nvim_create_autocmd('BufWritePost', {
  callback = function()
    require('lint').try_lint()
  end,
})
return servers
