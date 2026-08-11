-- luasnip.lua
-- Snippet engine + custom ICPC/CP templates.
--
-- Wired into blink.cmp via `snippets.preset = "luasnip"`, which is
-- LazyVim's own official integration path. This lets blink.cmp
-- auto-detect LuaSnip's expand/jump/active functions without you
-- having to hand-edit blink's source list (a common way people
-- accidentally break their completion menu when adding LuaSnip).

return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    build = (function()
      -- jsregexp is optional but improves some transform-based snippets.
      -- Skipped automatically if `make` isn't available (e.g. no build tools).
      if vim.fn.executable("make") == 0 then
        return nil
      end
      return "make install_jsregexp"
    end)(),
    dependencies = {
      "rafamadriz/friendly-snippets", -- already in your lockfile, just wasn't loaded by anything
    },
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load() -- loads friendly-snippets
      require("snippets.cpp") -- your own ICPC templates, see lua/snippets/cpp.lua
    end,
  },

  {
    "saghen/blink.cmp",
    dependencies = { "L3MON4D3/LuaSnip" },
    opts = {
      snippets = { preset = "luasnip" },
    },
  },
}
