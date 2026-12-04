local colors = require('catppuccin.palettes').get_palette 'mocha'

local theme = {
  base = { fg = colors.base, bg = colors.base },
  fill = { fg = colors.base, bg = colors.base },
  head = { fg = colors.mantle, bg = colors.mauve, style = 'bold' },
  current_tab = { fg = colors.mantle, bg = colors.blue, style = 'bold' },
  tab = { fg = colors.overlay2, bg = colors.surface0, style = 'NONE' },
  win = { fg = colors.text, bg = colors.surface0 },
  tail = { fg = colors.base, bg = colors.mauve, style = 'bold' },
}

local function get_session_name()
  local session_name = require('possession.session').get_session_name()
  if session_name == nil then
    return ' 󱙃 '
  else
    return ' 󰆓 ' .. session_name
  end
end

local open_tabs = {}

local tab_name = function(tab)
  local api = require 'tabby.module.api'
  local cur_win = api.get_tab_current_win(tab.id)
  if api.is_float_win(cur_win) then
    return '[Floating]'
  end
  local current_bufnr = vim.fn.getwininfo(cur_win)[1].bufnr
  local current_bufinfo = vim.fn.getbufinfo(current_bufnr)[1]
  local current_buf_name = vim.fn.fnamemodify(current_bufinfo.name, ':t')

  if string.find(current_buf_name, 'NvimTree') ~= nil then
    return '[File Explorer]'
  end

  if current_buf_name == 'NeogitStatus' then
    return '[Neogit]'
  end

  if open_tabs[current_bufinfo.name] == nil then
    local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ':p:h:t')
    open_tabs[current_bufinfo.name] = project_name
  end

  if current_buf_name == '' then
    return '[Empty]'
  else
    if open_tabs[current_bufinfo.name] == nil then
      return current_buf_name
    end

    return current_buf_name
  end
end

local tab_count = function()
  local num_tabs = #vim.api.nvim_list_tabpages()

  if num_tabs >= 1 then
    local tabpage_number = tostring(vim.api.nvim_tabpage_get_number(0))
    return tabpage_number .. '/' .. tostring(num_tabs) .. ' '
  end
end

local window_count = function(tab)
  local api = require 'tabby.module.api'
  local win_count = #api.get_tab_wins(tab.id)
  return ' ' .. win_count
end

require('tabby.tabline').set(function(line)
  return {
    {
      {
        get_session_name(),
        hl = theme.head,
        margin = ' ',
      },
      line.sep(' 󰇝 ', theme.fill, theme.head),
      { '󰓩 ', hl = theme.head },
      { tab_count(), hl = theme.head },
      line.sep('▒', theme.head, theme.base),
      line.sep(' ', theme.head, theme.base),
    },
    line.tabs().foreach(function(tab)
      local hl = tab.is_current() and theme.current_tab or theme.tab
      return {
        tab.is_current() and ' ' or ' ',
        tab_name(tab),
        window_count(tab),
        line.sep(' ', hl, theme.base),
        hl = hl,
        margin = ' ',
      }
    end),
    line.spacer(),
    hl = theme.base,
  }
end, { buf_name = { mode = 'unique' } })
