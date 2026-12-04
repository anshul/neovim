local servers = require 'nvim.lsp.servers'

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities({}, true),
})

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('_lsp_attach', { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    vim.api.nvim_buf_create_user_command(bufnr, 'Format', function()
      require('conform').format { async = true }
    end, { desc = 'Format current buffer using conform' })

    if client and vim.lsp.inline_completion and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlineCompletion, bufnr) then
      vim.lsp.inline_completion.enable(true, { bufnr = bufnr })
    end
  end,
})

for server_name, cfg in pairs(servers) do
  if cfg and next(cfg) ~= nil then
    vim.lsp.config(server_name, cfg)
  end
  vim.lsp.enable(server_name)
end

require('lazydev').setup {}

require('inc_rename').setup {
  show_message = true,
}

require 'nvim.lsp.formatters'
require 'nvim.lsp.linters'
