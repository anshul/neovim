local function js_formatter(bufnr)
  local has_biome = vim.fs.find({ 'biome.json', 'biome.jsonc' }, {
    path = vim.api.nvim_buf_get_name(bufnr),
    upward = true,
  })[1] ~= nil
  if has_biome then
    return { 'biome' }
  end
  return { 'prettierd' }
end

require('conform').setup {
  format_on_save = {
    timeout_ms = 500,
    lsp_format = 'fallback',
  },
  formatters_by_ft = {
    lua = { 'stylua' },
    nix = { 'alejandra' },
    sh = { 'shfmt' },
    go = { 'gofumpt' },
    rust = { 'rustfmt' },
    python = { 'ruff_organize_imports', 'ruff_format' },
    javascript = js_formatter,
    javascriptreact = js_formatter,
    typescript = js_formatter,
    typescriptreact = js_formatter,
    json = js_formatter,
    css = js_formatter,
    scss = { 'prettierd' },
    less = { 'prettierd' },
    svelte = { 'prettierd' },
    astro = { 'prettierd' },
    html = { 'prettierd' },
    yaml = { 'prettierd' },
    markdown = { 'prettierd' },
    typst = { 'typstyle' },
    kdl = { 'kdlfmt' },
    elixir = { 'mix' },
    heex = { 'mix' },
    eelixir = { 'mix' },
    ['_'] = { 'trim_newlines', 'trim_whitespace' },
  },
}
