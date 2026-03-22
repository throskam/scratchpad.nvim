local edit = require("scratchpad.edit")
local helpers = require("tests.helpers")
local window = require("scratchpad.window")

describe("edit", function()
  after_each(function()
    helpers.cleanup()
  end)

  describe("_get_context", function()
    it("returns a table with expected fields", function()
      local context = edit._get_context()
      assert.is_table(context)
      assert.is_string(context.file)
      assert.is_number(context.start_line)
      assert.is_number(context.end_line)
      assert.is_table(context.code_lines)
    end)

    it("captures current line when no selection", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line1", "line2", "line3" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      local context = edit._get_context()
      assert.are.equal(2, context.start_line)
      assert.are.equal(2, context.end_line)
    end)

    it("captures code lines from buffer", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line1", "line2", "line3" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      local context = edit._get_context()
      assert.are.equal("line2", context.code_lines[1])
    end)

    it("captures multiple lines in visual line mode selection", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line1", "line2", "line3", "line4", "line5" })
      vim.api.nvim_win_set_cursor(0, { 5, 0 })
      local original_mode = vim.fn.mode
      local original_line = vim.fn.line
      vim.fn.mode = function()
        return "V"
      end
      vim.fn.line = function(arg)
        if arg == "v" then
          return 2
        end
        return original_line(arg)
      end
      local context = edit._get_context()
      vim.fn.mode = original_mode
      vim.fn.line = original_line
      assert.are.equal(2, context.start_line)
      assert.are.equal(5, context.end_line)
      assert.are.equal(4, #context.code_lines)
      assert.are.equal("line2", context.code_lines[1])
      assert.are.equal("line5", context.code_lines[4])
    end)

    it("captures visual selection started from lower line moving up", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line1", "line2", "line3", "line4", "line5" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      local original_mode = vim.fn.mode
      local original_line = vim.fn.line
      vim.fn.mode = function()
        return "V"
      end
      vim.fn.line = function(arg)
        if arg == "v" then
          return 5
        end
        return original_line(arg)
      end
      local context = edit._get_context()
      vim.fn.mode = original_mode
      vim.fn.line = original_line
      assert.are.equal(2, context.start_line)
      assert.are.equal(5, context.end_line)
      assert.are.equal(4, #context.code_lines)
      assert.are.equal("line2", context.code_lines[1])
      assert.are.equal("line5", context.code_lines[4])
    end)

    it("captures visual block mode selection", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "line1", "line2", "line3" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      local original_mode = vim.fn.mode
      vim.fn.mode = function()
        return "v"
      end
      local context = edit._get_context()
      vim.fn.mode = original_mode
      assert.are.equal(2, context.start_line)
      assert.are.equal(2, context.end_line)
    end)

    it("handles empty file path for new buffers", function()
      local original_expand = vim.fn.expand
      vim.fn.expand = function(arg)
        if arg == "%" then
          return ""
        end
        return original_expand(arg)
      end
      local context = edit._get_context()
      vim.fn.expand = original_expand
      assert.are.equal("", context.file)
    end)
  end)

  describe("format_entry", function()
    it("creates entry with file path and line range header", function()
      local entry = {
        file = "test.lua",
        start_line = 5,
        end_line = 10,
        code_lines = {},
      }
      local lines = edit.format_entry(entry)
      assert.is_true(vim.list_contains(lines, "## test.lua:5-10"))
    end)

    it("includes code block with content when lines have content", function()
      local entry = {
        file = "test.lua",
        start_line = 1,
        end_line = 2,
        code_lines = { "local x = 1", "local y = 2" },
      }
      local lines = edit.format_entry(entry)
      assert.is_true(vim.list_contains(lines, "```lua"))
      assert.is_true(vim.list_contains(lines, "local x = 1"))
      assert.is_true(vim.list_contains(lines, "local y = 2"))
      assert.is_true(vim.list_contains(lines, "```"))
    end)

    it("omits code block when lines are all empty", function()
      local entry = {
        file = "test.lua",
        start_line = 1,
        end_line = 1,
        code_lines = { "", "", "" },
      }
      local lines = edit.format_entry(entry)
      assert.is_false(vim.list_contains(lines, "```lua"))
      assert.is_false(vim.list_contains(lines, "```"))
    end)

    it("includes code block if any line has content", function()
      local entry = {
        file = "test.lua",
        start_line = 1,
        end_line = 2,
        code_lines = { "", "code here" },
      }
      local lines = edit.format_entry(entry)
      assert.is_true(vim.list_contains(lines, "```lua"))
    end)

    it("handles single line entry", function()
      local entry = {
        file = "test.lua",
        start_line = 5,
        end_line = 5,
        code_lines = { "single line" },
      }
      local lines = edit.format_entry(entry)
      assert.is_true(vim.list_contains(lines, "## test.lua:5-5"))
      assert.is_true(vim.list_contains(lines, "single line"))
    end)

    it("handles multi-line entry", function()
      local entry = {
        file = "multi.lua",
        start_line = 10,
        end_line = 15,
        code_lines = { "line1", "line2", "line3", "line4", "line5", "line6" },
      }
      local lines = edit.format_entry(entry)
      assert.is_true(vim.list_contains(lines, "## multi.lua:10-15"))
      assert.are.equal(6, #entry.code_lines)
    end)
  end)

  describe("add", function()
    it("opens window before appending", function()
      local window_open_called = false
      local original_open = window.open
      window.open = function()
        window_open_called = true
        return original_open()
      end

      edit.add()

      assert.is_true(window_open_called)
      window.open = original_open
    end)

    it("appends formatted entry to window", function()
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "", "test code" })
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      edit.add()
      local lines = vim.api.nvim_buf_get_lines(window.bufnr, 0, -1, false)
      assert.is_true(#lines > 4)
      assert.is_true(vim.list_contains(lines, "```lua"))
      assert.is_true(vim.list_contains(lines, "test code"))
    end)
  end)
end)
