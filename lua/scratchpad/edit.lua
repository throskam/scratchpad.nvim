local M = {}
local window = require("scratchpad.window")

function M._get_context()
  local file = vim.fn.expand("%")
  local mode = vim.fn.mode()
  local has_selection = mode:match("[vV]")

  local start_line = vim.fn.line(".")
  local end_line = vim.fn.line(".")

  if has_selection then
    start_line = vim.fn.line("v")
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "x", false)
    end_line = vim.fn.line(".")
  end

  if start_line > end_line then
    start_line, end_line = end_line, start_line
  end

  local code_lines = {}
  if start_line >= 2 or end_line >= 2 then
    local source_buf = vim.api.nvim_get_current_buf()
    for i = start_line, end_line do
      local line = vim.api.nvim_buf_get_lines(source_buf, i - 1, i, false)[1] or ""
      table.insert(code_lines, line)
    end
  end

  return {
    file = file,
    start_line = start_line,
    end_line = end_line,
    code_lines = code_lines,
  }
end

function M.format_entry(entry)
  local has_content = false
  for _, line in ipairs(entry.code_lines) do
    if line and line ~= "" then
      has_content = true
      break
    end
  end

  local lines = {}
  table.insert(lines, "")
  table.insert(lines, string.format("## %s:%d-%d", entry.file, entry.start_line, entry.end_line))

  if has_content then
    table.insert(lines, "")
    table.insert(lines, "```lua")
    for _, line in ipairs(entry.code_lines) do
      table.insert(lines, line)
    end
    table.insert(lines, "```")
    table.insert(lines, "")
  end

  table.insert(lines, "")

  return lines
end

function M.add()
  local entry = M._get_context()

  local lines = M.format_entry(entry)
  window.open()
  window.append(lines)
  vim.cmd("startinsert")
end

return M
