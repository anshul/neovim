local colors = require('catppuccin.palettes').get_palette 'mocha'

local function grapple_status()
  local ok, grapple = pcall(require, 'grapple')
  if not ok then
    return ''
  end
  local status_text = grapple.statusline {}
  if not status_text or status_text == '' then
    return ''
  end
  local rhs = string.sub(status_text, 6):gsub('%s+$', '')
  if rhs == '' then
    return ''
  end
  return '󰛢 ' .. rhs
end

require('slimline').setup {
  style = 'bg',
  components = {
    left = { 'mode', 'git' },
    center = { 'path', grapple_status },
    right = { 'recording', 'diagnostics', 'filetype_lsp', 'progress' },
  },
  spaces = { components = '─', left = '', right = '' },
  sep = {
    hide = { first = false, last = false },
    left = '',
    right = '',
  },
  configs = {
    mode = { verbose = true },
    path = {
      directory = true,
      icons = { folder = ' ', modified = '', read_only = '' },
    },
    git = {
      icons = {
        branch = '',
        added = ' ',
        modified = ' ',
        removed = ' ',
      },
    },
    diagnostics = {
      verbose = true,
      icons = {
        ERROR = ' ',
        WARN = ' ',
        HINT = ' ',
        INFO = ' ',
      },
    },
    filetype_lsp = {},
    progress = { follow = 'mode', column = false, icon = ' ' },
    recording = {
      hl = { primary = 'Error' },
      icon = '󰻂 ',
    },
  },
}

local function set_hl_primary(name, fg, bg)
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, italic = true, bold = true })
end
local function set_hl_secondary(name, fg, bg)
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg })
end
local function set_hl_tertiary(name, fg, bg)
  vim.api.nvim_set_hl(0, name, { fg = fg, bg = bg, bold = true })
end

set_hl_tertiary('SlimlineModeNormal', colors.crust, colors.yellow)
set_hl_tertiary('SlimlineModeInsert', colors.crust, colors.green)
set_hl_tertiary('SlimlineModeVisual', colors.crust, colors.mauve)
set_hl_tertiary('SlimlineModeCommand', colors.crust, colors.peach)
set_hl_tertiary('SlimlineModePending', colors.crust, colors.red)

set_hl_primary('SlimlinePathPrimary', colors.crust, colors.mauve)
set_hl_primary('SlimlineGitPrimary', colors.crust, colors.blue)
set_hl_tertiary('SlimlineDiagnosticsPrimary', colors.crust, colors.peach)
set_hl_primary('SlimlineFiletype_lspPrimary', colors.crust, colors.green)

set_hl_secondary('SlimlinePathSecondary', colors.text, colors.surface0)
set_hl_secondary('SlimlineGitSecondary', colors.text, colors.surface0)
set_hl_secondary('SlimlineDiagnosticsSecondary', colors.text, colors.surface0)
set_hl_secondary('SlimlineFiletype_lspSecondary', colors.text, colors.surface0)

local tab_theme = {
  base = { fg = colors.base, bg = colors.base },
  fill = { fg = colors.base, bg = colors.base },
  head = { fg = colors.mantle, bg = colors.mauve, style = 'bold' },
  current_tab = { fg = colors.mantle, bg = colors.blue, style = 'bold' },
  tab = { fg = colors.overlay2, bg = colors.surface0, style = 'NONE' },
  win = { fg = colors.text, bg = colors.surface0 },
  tail = { fg = colors.base, bg = colors.mauve, style = 'bold' },
}

local function tab_name(tab)
  local api = require 'tabby.module.api'
  local cur_win = api.get_tab_current_win(tab.id)
  if api.is_float_win(cur_win) then
    return '[Floating]'
  end
  local wininfo = vim.fn.getwininfo(cur_win)[1]
  if not wininfo then
    return '[Empty]'
  end
  local bufinfo = vim.fn.getbufinfo(wininfo.bufnr)[1]
  if not bufinfo then
    return '[Empty]'
  end
  local name = vim.fn.fnamemodify(bufinfo.name, ':t')
  if name == 'NeogitStatus' then
    return '[Neogit]'
  end
  if name == '' then
    return '[Empty]'
  end
  return name
end

local function tab_count()
  local num_tabs = #vim.api.nvim_list_tabpages()
  if num_tabs >= 1 then
    local tabpage_number = tostring(vim.api.nvim_tabpage_get_number(0))
    return tabpage_number .. '/' .. tostring(num_tabs) .. ' '
  end
  return ''
end

local function window_count(tab)
  local api = require 'tabby.module.api'
  return ' ' .. #api.get_tab_wins(tab.id)
end

require('tabby.tabline').set(function(line)
  return {
    {
      { ' 󰓩 ', hl = tab_theme.head },
      { tab_count(), hl = tab_theme.head },
      line.sep('▒', tab_theme.head, tab_theme.base),
      line.sep(' ', tab_theme.head, tab_theme.base),
    },
    line.tabs().foreach(function(tab)
      local hl = tab.is_current() and tab_theme.current_tab or tab_theme.tab
      return {
        tab.is_current() and ' ' or ' ',
        tab_name(tab),
        window_count(tab),
        line.sep(' ', hl, tab_theme.base),
        hl = hl,
        margin = ' ',
      }
    end),
    line.spacer(),
    hl = tab_theme.base,
  }
end, { buf_name = { mode = 'unique' } })
