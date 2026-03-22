local config = require("scratchpad.config")
local edit = require("scratchpad.edit")
local tmux = require("scratchpad.tmux")
local window = require("scratchpad.window")

local M = {}

function M.setup(user_config)
  config.merge(user_config)
end

function M.open()
  window.open()
end

function M.close()
  window.close()
end

function M.edit()
  edit.add()
end

function M.add()
  edit.add()
end

function M.tmux_send(clear_after, send_prompt)
  local should_clear
  if clear_after ~= nil then
    should_clear = clear_after
  else
    should_clear = config.current.auto_clear
  end

  local prompt
  if send_prompt ~= nil then
    prompt = send_prompt
  else
    prompt = config.current.send_prompt
  end

  tmux.send(should_clear, prompt)
end

function M.clear()
  window.clear()
end

return M
