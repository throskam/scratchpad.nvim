---@diagnostic disable: duplicate-set-field
local config = require("scratchpad.config")
local helpers = require("tests.helpers")
local scratchpad = require("scratchpad")
local tmux = require("scratchpad.tmux")
local window = require("scratchpad.window")

describe("scratchpad", function()
  local original_tmux_panes

  before_each(function()
    original_tmux_panes = tmux._get_tmux_panes
    tmux._get_tmux_panes = function()
      return {}
    end
    helpers.cleanup()
    helpers.reset_config()
  end)

  after_each(function()
    tmux._get_tmux_panes = original_tmux_panes
    helpers.cleanup()
    helpers.reset_config()
  end)

  describe("setup", function()
    it("accepts user config", function()
      scratchpad.setup({ auto_clear = true })
      assert.is_true(config.current.auto_clear)
    end)

    it("merges config with defaults", function()
      scratchpad.setup({ send_prompt = "custom prompt" })
      assert.is_false(config.current.auto_clear)
      assert.are.equal("custom prompt", config.current.send_prompt)
    end)
  end)

  describe("open", function()
    it("opens the scratchpad window", function()
      scratchpad.open()
      assert.is_true(window._window_is_open())
    end)

    it("creates the scratchpad buffer", function()
      scratchpad.open()
      assert.is_true(window._buffer_is_created())
    end)
  end)

  describe("close", function()
    it("closes the scratchpad window", function()
      scratchpad.open()
      scratchpad.close()
      assert.is_false(window._window_is_open())
    end)

    it("preserves buffer content", function()
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      scratchpad.close()
      assert.is_true(window._buffer_is_created())
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.is_true(vim.list_contains(lines, "content"))
    end)
  end)

  describe("edit", function()
    it("opens window and appends entry", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "", "test code" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      scratchpad.edit()
      assert.is_true(window._window_is_open())
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.is_true(#lines > 4)
      assert.is_true(vim.list_contains(lines, "## :2-2"))
      assert.is_true(vim.list_contains(lines, "```lua"))
      assert.is_true(vim.list_contains(lines, "test code"))
      assert.is_true(vim.list_contains(lines, "```"))
    end)
  end)

  describe("add", function()
    it("opens scratchpad window", function()
      scratchpad.add()
      assert.is_true(window._window_is_open())
    end)

    it("appends entry to scratchpad", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "", "test code" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      scratchpad.add()
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.is_true(#lines > 4)
      assert.is_true(vim.list_contains(lines, "test code"))
    end)
  end)

  describe("tmux_send", function()
    it("calls tmux.send internally", function()
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })

      local send_called = false
      local original_send = tmux.send
      tmux.send = function()
        send_called = true
      end

      scratchpad.tmux_send(nil, true)

      assert.is_true(send_called)

      tmux.send = original_send
    end)

    it("restores clear_after flag after sending", function()
      config.current.clear_after = nil
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })

      tmux.send = function() end

      scratchpad.tmux_send(nil, true)

      assert.is_nil(config.current.clear_after)
    end)

    it("uses auto_clear from config when clear_after is nil", function()
      scratchpad.setup({ auto_clear = true })
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })

      local captured_clear
      tmux.send = function(clear)
        captured_clear = clear
      end

      scratchpad.tmux_send(nil, nil)

      assert.is_true(captured_clear)
    end)

    it("uses explicit clear_after value when not nil", function()
      scratchpad.setup({ auto_clear = true })
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })

      local captured_clear
      tmux.send = function(clear)
        captured_clear = clear
      end

      scratchpad.tmux_send(false, nil)

      assert.is_false(captured_clear)
    end)
  end)

  describe("clear", function()
    it("clears the scratchpad content", function()
      scratchpad.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      scratchpad.clear()
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.are.equal(1, #lines)
      assert.are.equal("", lines[1])
    end)
  end)
end)
