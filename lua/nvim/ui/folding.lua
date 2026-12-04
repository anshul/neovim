package.loaded['async'] = nil
for _, path in ipairs(vim.api.nvim_get_runtime_file('lua/async.lua', true)) do
  if path:find 'promise%-async' then
    package.loaded['async'] = dofile(path)
    break
  end
end

local function fold_handler(virtText, lnum, endLnum, width, truncate)
  local newVirtText = {}
  local suffix = (' ───────────────┤ 󰘕 %d lines ├─────╌╌╌╌╌'):format(endLnum - lnum)
  local sufWidth = vim.fn.strdisplaywidth(suffix)
  local targetWidth = width - sufWidth
  local curWidth = 0
  for _, chunk in ipairs(virtText) do
    local chunkText = chunk[1]
    local chunkWidth = vim.fn.strdisplaywidth(chunkText)
    if targetWidth > curWidth + chunkWidth then
      table.insert(newVirtText, chunk)
    else
      chunkText = truncate(chunkText, targetWidth - curWidth)
      table.insert(newVirtText, { chunkText, chunk[2] })
      chunkWidth = vim.fn.strdisplaywidth(chunkText)
      if curWidth + chunkWidth < targetWidth then
        suffix = suffix .. (' '):rep(targetWidth - curWidth - chunkWidth)
      end
      break
    end
    curWidth = curWidth + chunkWidth
  end
  table.insert(newVirtText, { suffix, 'UfoFoldedFg' })
  return newVirtText
end

require('ufo').setup {
  enable_get_fold_virt_text = true,
  provider_selector = function(bufnr)
    if vim.b[bufnr].ufo_disable then
      return ''
    end
    return { 'treesitter', 'indent' }
  end,
  fold_virt_text_handler = fold_handler,
  preview = {
    win_config = { border = 'rounded', winblend = 0 },
  },
}
