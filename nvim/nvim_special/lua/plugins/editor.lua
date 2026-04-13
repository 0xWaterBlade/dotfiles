-- editor.lua
-- Editor/UI plugins
-- Optimized for Yusuf (Eng. Joe) | CTF, CP, Red Teaming
-- Stable. Defensive. No conflicts.

return {

  ------------------------------------------------------------
  -- 1. Flash navigation (disabled safely)
  ------------------------------------------------------------
  {
    "folke/flash.nvim",
    enabled = false,
  },

  ------------------------------------------------------------
  -- 2. Oil.nvim (Edit directories like buffers - Legend Level)
  ------------------------------------------------------------
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        columns = { "icon" },
        keymaps = {
          ["<CR>"] = "actions.select",
          ["<C-p>"] = "actions.preview",
          ["-"] = "actions.parent",
        },
        view_options = { show_hidden = true },
      })
    end,
    keys = {
      { "-", "<CMD>Oil<CR>", desc = "Open parent directory in Oil" },
    },
  },

  ------------------------------------------------------------
  -- 3. Smart-Splits (Seamless Tmux + Nvim navigation)
  ------------------------------------------------------------
  {
    "mrjones2014/smart-splits.nvim",
    lazy = false,
    keys = {
      { "<C-h>", function() require("smart-splits").move_cursor_left() end, desc = "Move to left split" },
      { "<C-j>", function() require("smart-splits").move_cursor_down() end, desc = "Move to bottom split" },
      { "<C-k>", function() require("smart-splits").move_cursor_up() end, desc = "Move to top split" },
      { "<C-l>", function() require("smart-splits").move_cursor_right() end, desc = "Move to right split" },
    },
  },

  ------------------------------------------------------------
  -- 4. Highlight colors
  ------------------------------------------------------------
  {
    "brenoprata10/nvim-highlight-colors",
    event = "BufReadPre",
    opts = {
      render = "background",
      enable_hex = true,
      enable_tailwind = true,
    },
  },

  ------------------------------------------------------------
  -- 5. Telescope (Core navigation with Hidden files focus)
  ------------------------------------------------------------
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-file-browser.nvim",
      "debugloop/telescope-undo.nvim", -- Visual Undo history
    },
    keys = {
      { "<leader>ff", function() require("telescope.builtin").find_files({ hidden = true }) end, desc = "Find files" },
      { "<leader>fg", function() require("telescope.builtin").live_grep({ additional_args = { "--hidden" } }) end, desc = "Live grep" },
      { "<leader>fu", "<cmd>Telescope undo<cr>", desc = "Telescope undo" },
      -- Keep your other keymaps as they are...
    },
    config = function(_, opts)
      local telescope = require("telescope")
      opts.defaults = vim.tbl_deep_extend("force", opts.defaults or {}, {
        prompt_prefix = "   ",
        selection_caret = "❯ ",
        sorting_strategy = "ascending",
        layout_config = { prompt_position = "top" },
        winblend = 0,
      })
      telescope.setup(opts)
      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "undo")
      pcall(telescope.load_extension, "file_browser")
    end,
  },

  ------------------------------------------------------------
  -- 6. Buffer cleanup
  ------------------------------------------------------------
  {
    "kazhala/close-buffers.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>bh", function() require("close_buffers").delete({ type = "hidden" }) end, desc = "Close hidden buffers" },
    },
  },

  ------------------------------------------------------------
  -- 7. Completion UI tweaks (Blink.cmp)
  ------------------------------------------------------------
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = { winblend = vim.o.pumblend },
      },
    },
  },
}
