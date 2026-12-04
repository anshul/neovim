local function fold_text(virt_text, lnum, end_lnum, width, truncate)
  local result = {}
  local suffix = (' ───────────────┤ 󰘕 %d lines ├─────╌╌╌╌╌'):format(end_lnum - lnum)
  local target_width = width - vim.fn.strdisplaywidth(suffix)
  local cur_width = 0
  for _, chunk in ipairs(virt_text) do
    local text = chunk[1]
    local chunk_width = vim.fn.strdisplaywidth(text)
    if target_width > cur_width + chunk_width then
      table.insert(result, chunk)
    else
      text = truncate(text, target_width - cur_width)
      table.insert(result, { text, chunk[2] })
      chunk_width = vim.fn.strdisplaywidth(text)
      if cur_width + chunk_width < target_width then
        suffix = suffix .. (' '):rep(target_width - cur_width - chunk_width)
      end
      break
    end
    cur_width = cur_width + chunk_width
  end
  table.insert(result, { suffix, 'UfoFoldedFg' })
  return result
end

local ufo = require 'ufo'
ufo.setup {
  enable_get_fold_virt_text = true,
  provider_selector = function(bufnr)
    if vim.b[bufnr].large_file then
      return ''
    end
    return { 'treesitter', 'indent' }
  end,
  fold_virt_text_handler = fold_text,
  preview = { win_config = { border = 'rounded', winblend = 0 } },
}

local map = function(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { desc = desc })
end
map('zR', ufo.openAllFolds, 'Open all folds')
map('zM', ufo.closeAllFolds, 'Close all folds')
map('zK', function()
  if not ufo.peekFoldedLinesUnderCursor() then
    vim.lsp.buf.hover()
  end
end, 'Peek fold or hover')
for level = 1, 5 do
  map('z' .. level, function()
    ufo.closeFoldsWith(level)
  end, 'Close folds with level ' .. level)
end
map('zz', 'za', 'Toggle fold')
