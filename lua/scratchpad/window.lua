local M = {}

function M._buffer_is_created()
  return M.bufnr ~= nil and vim.api.nvim_buf_is_valid(M.bufnr)
end

function M._buffer_create()
  if M._buffer_is_created() then
    return
  end
  M.bufnr = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(M.bufnr, "buflisted", false)
  vim.api.nvim_buf_set_option(M.bufnr, "filetype", "markdown")
end

function M._buffer_append(lines)
  if not M._buffer_is_created() then
    M._buffer_create()
  end
  local line_count = vim.api.nvim_buf_line_count(M.bufnr)
  vim.api.nvim_buf_set_lines(M.bufnr, line_count, line_count, false, lines)
end

function M._buffer_get_lines()
  if not M._buffer_is_created() then
    return ""
  end
  local lines = vim.api.nvim_buf_get_lines(M.bufnr, 0, -1, false)
  return table.concat(lines, "\n")
end

function M._buffer_clear()
  if not M._buffer_is_created() then
    return
  end
  vim.api.nvim_buf_set_lines(M.bufnr, 0, -1, false, {})
end

function M._window_is_open()
  return M.winid ~= nil and vim.api.nvim_win_is_valid(M.winid)
end

function M._window_open()
  if M._window_is_open() then
    vim.api.nvim_set_current_win(M.winid)
    return
  end

  if not M._buffer_is_created() then
    M._buffer_create()
  end

  local height = math.floor(vim.o.lines * 0.8)
  local width = math.floor(vim.o.columns * 0.8)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  M.winid = vim.api.nvim_open_win(M.bufnr, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " Scratchpad ",
    title_pos = "center",
  })

  vim.api.nvim_win_set_option(M.winid, "wrap", true)
  vim.api.nvim_win_set_option(M.winid, "number", true)
  vim.api.nvim_win_set_option(M.winid, "relativenumber", false)

  vim.keymap.set("n", "<Esc>", function()
    require("scratchpad").close()
  end, { buffer = M.bufnr, nowait = true })
end

function M._window_append(lines)
  M._buffer_append(lines)
  if M._window_is_open() then
    local new_line_count = vim.api.nvim_buf_line_count(M.bufnr)
    vim.api.nvim_win_set_cursor(M.winid, { new_line_count, 0 })
  end
end

function M._window_close()
  if not M._window_is_open() then
    return
  end
  vim.api.nvim_win_close(M.winid, true)
  M.winid = nil
end

M.open = M._window_open
M.close = M._window_close
M.clear = M._buffer_clear
M.append = M._window_append
M.get_content = M._buffer_get_lines

return M
