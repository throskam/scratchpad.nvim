local config = require("scratchpad.config")
local helpers = require("tests.helpers")

describe("config", function()
  local original_current

  before_each(function()
    original_current = config.current
  end)

  after_each(function()
    config.current = original_current
    helpers.reset_config()
  end)

  describe("defaults", function()
    it("has auto_clear set to false", function()
      assert.is_false(config.defaults.auto_clear)
    end)

    it("has a send_prompt string", function()
      assert.is_string(config.defaults.send_prompt)
      assert.is_true(#config.defaults.send_prompt > 0)
    end)
  end)

  describe("merge", function()
    it("returns defaults when no config provided", function()
      config.current = vim.deepcopy(config.defaults)
      local result = config.merge(nil)
      assert.is_false(result.auto_clear)
      assert.is_string(result.send_prompt)
    end)

    it("merges user config with defaults", function()
      local user_config = { auto_clear = true }
      local result = config.merge(user_config)
      assert.is_true(result.auto_clear)
    end)

    it("preserves default send_prompt when not in user config", function()
      local user_config = { auto_clear = true }
      config.merge(user_config)
      assert.is_string(config.current.send_prompt)
      assert.equal(config.defaults.send_prompt, config.current.send_prompt)
    end)

    it("allows overriding send_prompt", function()
      local user_config = { send_prompt = "Custom prompt" }
      local result = config.merge(user_config)
      assert.equal("Custom prompt", result.send_prompt)
    end)

    it("validates that user_config is a table", function()
      local ok = pcall(function()
        config.merge("not a table")
      end)
      assert.is_false(ok)
    end)

    it("rejects non-table config types", function()
      local ok = pcall(function()
        config.merge(123)
      end)
      assert.is_false(ok)
    end)

    it("rejects boolean for auto_clear", function()
      local ok = pcall(function()
        config.merge({ auto_clear = "true" })
      end)
      assert.is_false(ok)
    end)

    it("rejects number for send_prompt", function()
      local ok = pcall(function()
        config.merge({ send_prompt = 123 })
      end)
      assert.is_false(ok)
    end)
  end)
end)
