---@diagnostic disable: duplicate-set-field
local helpers = require("tests.helpers")
local tmux = require("scratchpad.tmux")
local window = require("scratchpad.window")

describe("tmux", function()
  local original_get_panes

  before_each(function()
    original_get_panes = tmux._get_tmux_panes
    tmux._get_tmux_panes = function()
      return {}
    end
    window.bufnr = vim.api.nvim_create_buf(false, true)
  end)

  after_each(function()
    tmux._get_tmux_panes = original_get_panes
    helpers.cleanup()
    helpers.reset_config()
  end)

  describe("_get_tmux_panes", function()
    it("returns a table", function()
      local panes = tmux._get_tmux_panes()
      assert.is_table(panes)
    end)
  end)

  describe("_send", function()
    local original_get_shell_error
    local original_notify
    local original_system

    before_each(function()
      original_get_shell_error = tmux._get_shell_error
      original_notify = vim.notify
      original_system = vim.fn.system
    end)

    after_each(function()
      tmux._get_shell_error = original_get_shell_error
      vim.notify = original_notify
      vim.fn.system = original_system
    end)

    it("notifies on send failure", function()
      local notify_msg = ""
      tmux._get_shell_error = function()
        return 1
      end
      vim.notify = function(msg)
        notify_msg = msg
      end
      vim.fn.system = function()
        return ""
      end
      tmux._send("session:1.1", "test", nil)
      assert.is_true(notify_msg:find("Failed to send") ~= nil)
    end)

    it("calls tmux send-keys with content", function()
      local system_calls = {}
      vim.fn.system = function(cmd)
        table.insert(system_calls, cmd)
        return ""
      end
      tmux._send("session:1.1", "test content", nil, false)
      assert.is_true(vim.list_contains(system_calls, "tmux send-keys -t 'session:1.1' 'test content'"))
    end)

    it("escapes single quotes in content", function()
      local system_calls = {}
      vim.fn.system = function(cmd)
        table.insert(system_calls, cmd)
        return ""
      end
      tmux._send("session:1.1", "test's content", nil, false)
      assert.is_true(vim.list_contains(system_calls, "tmux send-keys -t 'session:1.1' 'test'\\''s content'"))
    end)

    it("sends prompt before content when provided", function()
      local system_calls = {}
      vim.fn.system = function(cmd)
        table.insert(system_calls, cmd)
        return ""
      end
      tmux._send("session:1.1", "content", "prompt text", false)
      local prompt_call = nil
      for _, call in ipairs(system_calls) do
        if call:find("prompt text") then
          prompt_call = call
          break
        end
      end
      assert.is_not_nil(prompt_call)
    end)

    it("switches to target pane after sending", function()
      local switch_call = false
      local system_calls = {}
      vim.fn.system = function(cmd)
        table.insert(system_calls, cmd)
        local found = string.find(cmd, "switch%-client")
        if found then
          switch_call = true
        end
        return ""
      end
      tmux._get_shell_error = function()
        return 0
      end
      tmux._send("session:1.1", "content", nil, false)
      assert.is_true(switch_call)
    end)
  end)

  describe("send", function()
    local original_notify
    local original_ui_select
    local original_send
    local notify_msg
    local ui_select_called
    local captured_prompt
    local captured_clear_after

    before_each(function()
      original_notify = vim.notify
      original_ui_select = vim.ui.select
      original_send = tmux._send
      notify_msg = nil
      ui_select_called = false
      captured_prompt = nil
      captured_clear_after = nil
      vim.notify = function(msg)
        notify_msg = msg
      end
      vim.ui.select = function(_, _, on_choice)
        ui_select_called = true
        on_choice(nil)
      end
      tmux._send = function(_, _, prompt, clear)
        captured_prompt = prompt
        captured_clear_after = clear
      end
    end)

    after_each(function()
      vim.notify = original_notify
      vim.ui.select = original_ui_select
      tmux._send = original_send
    end)

    it("warns when buffer is empty", function()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, {})
      tmux.send()
      assert.is_true(notify_msg:find("No scratchpad content") ~= nil)
    end)

    it("warns when no tmux panes found", function()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      tmux.send()
      assert.is_true(notify_msg:find("No tmux panes") ~= nil)
    end)

    it("selects pane when only one pane exists", function()
      tmux._get_tmux_panes = function()
        return { { id = "session:1.1", display = "session:1.1 [test]" } }
      end
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      tmux.send()
      assert.is_false(ui_select_called)
    end)

    it("prompts for selection when multiple panes exist", function()
      tmux._get_tmux_panes = function()
        return {
          { id = "session:1.1", display = "session:1.1 [test1]" },
          { id = "session:2.1", display = "session:2.1 [test2]" },
        }
      end
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      tmux.send()
      assert.is_true(ui_select_called)
    end)

    it("passes send_prompt to _send", function()
      tmux._get_tmux_panes = function()
        return { { id = "session:1.1", display = "session:1.1 [test]" } }
      end
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      tmux.send(false, "custom prompt")
      assert.are.equal("custom prompt", captured_prompt)
    end)

    it("passes clear_after flag to _send", function()
      tmux._get_tmux_panes = function()
        return { { id = "session:1.1", display = "session:1.1 [test]" } }
      end
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      tmux.send(true, nil)
      assert.is_true(captured_clear_after)
    end)
  end)
end)
