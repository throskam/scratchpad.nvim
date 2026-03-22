local helpers = require("tests.helpers")
local window = require("scratchpad.window")

describe("window", function()
  describe("_buffer_is_created", function()
    it("returns false when bufnr is nil", function()
      window.bufnr = nil
      assert.is_false(window._buffer_is_created())
    end)

    it("returns false when bufnr is invalid", function()
      window.bufnr = 9999
      assert.is_false(window._buffer_is_created())
    end)

    it("returns true when bufnr is valid", function()
      window.bufnr = vim.api.nvim_create_buf(false, true)
      assert.is_true(window._buffer_is_created())
      vim.api.nvim_buf_delete(window.bufnr, { force = true })
      window.bufnr = nil
    end)
  end)

  describe("_buffer_create", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("creates a buffer with markdown filetype", function()
      window.bufnr = nil
      window._buffer_create()
      assert.is_true(window._buffer_is_created())
      assert.are.equal("markdown", vim.api.nvim_buf_get_option(window.bufnr, "filetype"))
    end)

    it("does nothing if buffer already exists", function()
      window.bufnr = vim.api.nvim_create_buf(false, true)
      local original_bufnr = window.bufnr
      window._buffer_create()
      assert.are.equal(original_bufnr, window.bufnr)
    end)
  end)

  describe("_buffer_append", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("creates buffer if not created", function()
      window.bufnr = nil
      window._buffer_append({ "line1", "line2" })
      assert.is_true(window._buffer_is_created())
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.are.equal(3, #lines)
    end)

    it("appends to existing buffer content", function()
      window._buffer_create()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "" })
      window._buffer_append({ "new1", "new2" })
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.are.equal(3, #lines)
      assert.are.equal("new1", lines[2])
      assert.are.equal("new2", lines[3])
    end)
  end)

  describe("_buffer_get_lines", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("returns empty string when buffer not created", function()
      window.bufnr = nil
      local result = window._buffer_get_lines()
      assert.are.equal("", result)
    end)

    it("returns content as concatenated string", function()
      window._buffer_create()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "line1", "line2" })
      local result = window._buffer_get_lines()
      assert.are.equal("line1\nline2", result)
    end)
  end)

  describe("_buffer_clear", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("clears buffer content", function()
      window._buffer_create()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      window._buffer_clear()
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.are.equal(1, #lines)
      assert.are.equal("", lines[1])
    end)

    it("does nothing if buffer not created", function()
      window.bufnr = nil
      window._buffer_clear()
      assert.is_nil(window.bufnr)
    end)
  end)

  describe("_window_is_open", function()
    it("returns false when winid is nil", function()
      window.winid = nil
      assert.is_false(window._window_is_open())
    end)

    it("returns false when winid is invalid", function()
      window.winid = 9999
      assert.is_false(window._window_is_open())
    end)
  end)

  describe("open", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("creates a buffer and opens a window", function()
      assert.is_false(window._buffer_is_created())
      window.open()
      assert.is_true(window._buffer_is_created())
      assert.is_true(window._window_is_open())
    end)

    it("sets buffer filetype to markdown", function()
      window.open()
      assert.are.equal("markdown", vim.api.nvim_buf_get_option(window.bufnr, "filetype"))
    end)

    it("sets window options", function()
      window.open()
      assert.is_true(vim.api.nvim_win_get_option(window.winid, "wrap"))
      assert.is_true(vim.api.nvim_win_get_option(window.winid, "number"))
      assert.is_false(vim.api.nvim_win_get_option(window.winid, "relativenumber"))
    end)

    it("sets Esc keymap to close window", function()
      window.open()
      local keymaps = vim.api.nvim_buf_get_keymap(window.bufnr, "n")
      local esc_map = nil
      for _, map in ipairs(keymaps) do
        if map.lhs == "<Esc>" then
          esc_map = map
          break
        end
      end
      assert.is_not_nil(esc_map)
    end)

    it("reuses existing buffer when reopening", function()
      window.open()
      local first_bufnr = window.bufnr
      vim.api.nvim_win_close(window.winid, true)
      window.winid = nil
      window.open()
      assert.are.equal(first_bufnr, window.bufnr)
    end)

    it("focuses existing window if already open", function()
      window.open()
      local first_winid = window.winid
      window.open()
      assert.are.equal(first_winid, window.winid)
    end)
  end)

  describe("close", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("closes the floating window", function()
      window.open()
      local winid = window.winid
      window.close()
      assert.is_false(vim.api.nvim_win_is_valid(winid))
    end)

    it("preserves buffer content after closing", function()
      window.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "test content" })
      local bufnr = window.bufnr
      window.close()
      assert.is_true(vim.api.nvim_buf_is_valid(bufnr))
      local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
      assert.is_true(vim.list_contains(lines, "test content"))
    end)

    it("does nothing if window not open", function()
      window.bufnr = nil
      window.winid = nil
      window.close()
      assert.is_nil(window.winid)
    end)
  end)

  describe("clear", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("clears buffer content", function()
      window.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "content" })
      window.clear()
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.are.equal(1, #lines)
      assert.are.equal("", lines[1])
    end)
  end)

  describe("append", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("appends lines to buffer", function()
      window.append({ "line1" })
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.is_true(vim.list_contains(lines, "line1"))
    end)

    it("moves cursor to end of buffer", function()
      window.open()
      window.append({ "line1" })
      local cursor = vim.api.nvim_win_get_cursor(window.winid)
      local line_count = vim.api.nvim_buf_line_count(window.bufnr)
      assert.are.equal(line_count, cursor[1])
    end)
  end)

  describe("get_content", function()
    after_each(function()
      helpers.cleanup()
    end)

    it("returns empty string when no buffer", function()
      window.bufnr = nil
      local content = window.get_content()
      assert.are.equal("", content)
    end)

    it("returns buffer content as string", function()
      window.open()
      vim.api.nvim_buf_set_lines(window.bufnr, 0, -1, false, { "a", "b", "c" })
      local content = window.get_content()
      assert.are.equal("a\nb\nc", content)
    end)
  end)
end)
