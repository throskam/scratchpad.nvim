---@diagnostic disable: duplicate-set-field
local M = {}
local config = require("scratchpad.config")
local tmux = require("scratchpad.tmux")
local window = require("scratchpad.window")

function M.cleanup()
  if window.winid and vim.api.nvim_win_is_valid(window.winid) then
    vim.api.nvim_win_close(window.winid, true)
  end
  window.winid = nil
  if window.bufnr and vim.api.nvim_buf_is_valid(window.bufnr) then
    vim.api.nvim_buf_delete(window.bufnr, { force = true })
  end
  window.bufnr = nil
end

function M.reset_config()
  config.current = vim.deepcopy(config.defaults)
end

function M.with_window(fn)
  return function()
    M.cleanup()
    fn()
  end
end

function M.setup_for_init(overrides)
  local original_tmux_panes = tmux._get_tmux_panes
  tmux._get_tmux_panes = function()
    return overrides and overrides.tmux_panes or {}
  end
  M.cleanup()
  M.reset_config()
  return function()
    tmux._get_tmux_panes = original_tmux_panes
    M.cleanup()
    M.reset_config()
  end
end

return M
