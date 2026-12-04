local nix_ok, nix_info = pcall(require, vim.g.nix_info_plugin_name or 'nix-info')
local nixpkgs_path = nix_ok and nix_info(nil, 'info', 'nixpkgsPath') or nil
local nixpkgs_expr = nixpkgs_path and ('import ' .. nixpkgs_path .. ' {}') or 'import <nixpkgs> {}'

local servers = {}

servers.lua_ls = {
  filetypes = { 'lua' },
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      formatters = { ignoreComments = true },
      signatureHelp = { enabled = true },
      diagnostics = {
        globals = { 'vim' },
        disable = { 'missing-fields' },
      },
      telemetry = { enabled = false },
    },
  },
}

servers.basedpyright = {
  settings = {
    basedpyright = {
      analysis = { typeCheckingMode = 'standard' },
    },
  },
}

servers.ruff = {}

servers.nixd = {
  filetypes = { 'nix' },
  settings = {
    nixd = {
      nixpkgs = { expr = nixpkgs_expr },
    },
  },
}

servers.expert = {}

servers.ruby_lsp = {
  root_dir = function(bufnr, on_dir)
    if vim.fn.executable 'ruby-lsp' == 0 then
      return
    end
    local root = vim.fs.root(bufnr, { 'Gemfile', '.git' })
    if root then
      on_dir(root)
    end
  end,
}

servers.vtsls = {}
servers.eslint = {}
servers.gopls = {}
servers.astro = {}
servers.bashls = {}
servers.dockerls = {}
servers.jsonls = {}
servers.yamlls = {}
servers.cssls = {}
servers.html = {}
servers.svelte = {}
servers.tailwindcss = {}
servers.tinymist = {}
servers.texlab = {}

servers.harper_ls = {
  filetypes = { 'markdown', 'gitcommit', 'typst', 'html', 'text' },
}

servers.markdown_oxide = {
  capabilities = {
    workspace = {
      didChangeWatchedFiles = {
        dynamicRegistration = false,
      },
    },
  },
}

servers.copilot = {}

return servers
