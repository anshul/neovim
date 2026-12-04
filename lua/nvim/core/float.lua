local M = {}

local term_state = { buf = nil, win = nil }
local scratch_state = { buf = nil, win = nil }

local function open_float(buf, opts)
  opts = opts or {}
  local width = math.floor(vim.o.columns * (opts.width or 0.85))
  local height = math.floor(vim.o.lines * (opts.height or 0.85))
  local col = math.floor((vim.o.columns - width) / 2)
  local row = math.floor((vim.o.lines - height) / 2)
  return vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = col,
    row = row,
    style = 'minimal',
    border = 'rounded',
    title = opts.title,
    title_pos = opts.title and 'center' or nil,
  })
end

function M.float_term(cmd, title)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = open_float(buf, { width = 0.9, height = 0.9, title = title })
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
      end)
    end,
  })
  vim.cmd 'startinsert'
end

function M.lazygit()
  M.float_term('lazygit', ' LazyGit ')
end

function M.toggle_terminal()
  if term_state.win and vim.api.nvim_win_is_valid(term_state.win) then
    vim.api.nvim_win_hide(term_state.win)
    term_state.win = nil
    return
  end
  if not term_state.buf or not vim.api.nvim_buf_is_valid(term_state.buf) then
    term_state.buf = vim.api.nvim_create_buf(false, true)
    term_state.win = open_float(term_state.buf, { width = 0.85, height = 0.8, title = ' Terminal ' })
    vim.fn.jobstart(vim.o.shell, {
      term = true,
      on_exit = function()
        vim.schedule(function()
          if term_state.win and vim.api.nvim_win_is_valid(term_state.win) then
            vim.api.nvim_win_close(term_state.win, true)
          end
          term_state.win = nil
          term_state.buf = nil
        end)
      end,
    })
  else
    term_state.win = open_float(term_state.buf, { width = 0.85, height = 0.8, title = ' Terminal ' })
  end
  vim.cmd 'startinsert'
end

function M.toggle_scratch()
  if scratch_state.win and vim.api.nvim_win_is_valid(scratch_state.win) then
    vim.api.nvim_win_hide(scratch_state.win)
    scratch_state.win = nil
    return
  end
  if not scratch_state.buf or not vim.api.nvim_buf_is_valid(scratch_state.buf) then
    scratch_state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[scratch_state.buf].buftype = 'nofile'
    vim.bo[scratch_state.buf].filetype = 'markdown'
  end
  scratch_state.win = open_float(scratch_state.buf, { width = 0.7, height = 0.7, title = ' Scratch ' })
end

function M.gitbrowse()
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' then
    vim.notify('No file in current buffer', vim.log.levels.WARN)
    return
  end
  local line = vim.fn.line '.'
  local rel = vim.fn.fnamemodify(file, ':.')
  vim.system({ 'gh', 'browse', rel .. ':' .. line }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify('gh browse failed: ' .. (res.stderr or ''), vim.log.levels.ERROR)
      end)
    end
  end)
end

function M.on_rename_file(from, to)
  local changes = {
    files = {
      {
        oldUri = vim.uri_from_fname(from),
        newUri = vim.uri_from_fname(to),
      },
    },
  }
  for _, client in ipairs(vim.lsp.get_clients()) do
    if client:supports_method 'workspace/willRenameFiles' then
      local resp = client:request_sync('workspace/willRenameFiles', changes, 1000, 0)
      if resp and resp.result then
        vim.lsp.util.apply_workspace_edit(resp.result, client.offset_encoding)
      end
    end
  end
  for _, client in ipairs(vim.lsp.get_clients()) do
    if client:supports_method 'workspace/didRenameFiles' then
      client:notify('workspace/didRenameFiles', changes)
    end
  end
end

function M.rename_file()
  local old = vim.api.nvim_buf_get_name(0)
  if old == '' then
    vim.notify('Buffer has no file name', vim.log.levels.WARN)
    return
  end
  vim.ui.input({ prompt = 'Rename to: ', default = old, completion = 'file' }, function(new)
    if not new or new == '' or new == old then
      return
    end
    local ok, err = vim.uv.fs_rename(old, new)
    if not ok then
      vim.notify('Rename failed: ' .. tostring(err), vim.log.levels.ERROR)
      return
    end
    M.on_rename_file(old, new)
    vim.cmd.edit(vim.fn.fnameescape(new))
    vim.cmd 'silent! bwipeout #'
  end)
end

function M.peek_definition()
  local params = vim.lsp.util.make_position_params(0, 'utf-8')
  vim.lsp.buf_request(0, 'textDocument/definition', params, function(err, result)
    if err or not result or vim.tbl_isempty(result) then
      vim.notify('No definition found', vim.log.levels.INFO)
      return
    end
    local loc = vim.islist(result) and result[1] or result
    local uri = loc.targetUri or loc.uri
    local range = loc.targetSelectionRange or loc.range
    if not uri or not range then
      return
    end
    local bufnr = vim.uri_to_bufnr(uri)
    vim.fn.bufload(bufnr)
    local start_line = range.start.line
    local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, start_line + 20, false)
    local ft = vim.bo[bufnr].filetype
    vim.lsp.util.open_floating_preview(lines, ft, { border = 'rounded' })
  end)
end

function M.bufdelete_all()
  local bufremove = require 'mini.bufremove'
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      bufremove.delete(buf, false)
    end
  end
end

return M
