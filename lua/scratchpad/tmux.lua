local window = require("scratchpad.window")

local M = {}

function M._get_tmux_panes()
  local fmt = "#{session_name}:#{window_index}.#{pane_index} [#{pane_current_command}]"
  local output = vim.fn.system("tmux list-panes -a -F '" .. fmt .. "'")
  if vim.v.shell_error ~= 0 then
    return {}
  end

  local panes = {}
  for line in output:gmatch("[^\r\n]+") do
    local pane_id = line:match("^([^%s]+)")
    if pane_id then
      table.insert(panes, { id = pane_id, display = line })
    end
  end
  return panes
end

function M._get_shell_error()
  return vim.v.shell_error
end

function M._send(pane, content, prompt, clear_after)
  if prompt then
    local prompt_escaped = prompt:gsub("'", "'\\''")
    vim.fn.system(string.format("tmux send-keys -t '%s' '%s'", pane, prompt_escaped))
  end

  local escaped = content:gsub("'", "'\\''")
  vim.fn.system(string.format("tmux send-keys -t '%s' '%s'", pane, escaped))

  if M._get_shell_error() ~= 0 then
    ---@diagnostic disable-next-line: redundant-parameter
    vim.notify("scratchpad.nvim: Failed to send to tmux pane '" .. pane .. "'", vim.log.levels.ERROR)
    return
  end

  vim.fn.system(string.format("tmux switch-client -t '%s'", pane))

  if clear_after then
    window.clear()
  end
end

function M.send(clear_after, send_prompt)
  local content = window.get_content()
  if content == "" then
    ---@diagnostic disable-next-line: redundant-parameter
    vim.notify("scratchpad.nvim: No scratchpad content to send", vim.log.levels.WARN)
    return
  end

  local panes = M._get_tmux_panes()

  if #panes == 0 then
    ---@diagnostic disable-next-line: redundant-parameter
    vim.notify("scratchpad.nvim: No tmux panes found", vim.log.levels.WARN)
  elseif #panes == 1 then
    M._send(panes[1].id, content, send_prompt, clear_after)
  else
    vim.ui.select(panes, {
      prompt = "Select tmux pane:",
      format_item = function(item)
        return item.display
      end,
    }, function(selected)
      if selected then
        M._send(selected.id, content, send_prompt, clear_after)
      end
    end)
  end
end

return M
