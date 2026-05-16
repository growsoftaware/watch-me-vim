-- Placeholder spec for the Neovim configuration layer.
--
-- This file will eventually be executed by plenary.nvim's busted runner
-- (`PlenaryBustedDirectory`). It exists today so the test directory is
-- already wired up before Chapter 11 (init.lua from scratch) lands.
--
-- Run with (after plenary.nvim is installed):
--   nvim --headless --noplugin \
--     -u tests/nvim/minimal_init.lua \
--     -c "PlenaryBustedDirectory tests/nvim/spec/ { minimal_init = 'tests/nvim/minimal_init.lua' }"
--
-- See tests/nvim/README.md for the long-form explanation.

describe("watch-me-vim nvim scaffold", function()
  it("trivially asserts truth", function()
    assert.is_true(true)
  end)

  it("has access to Lua standard library", function()
    assert.is_function(string.format)
    assert.equals("hello", string.format("hello"))
  end)
end)
