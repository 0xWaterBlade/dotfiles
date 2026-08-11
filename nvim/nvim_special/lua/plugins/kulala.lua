-- kulala.lua
-- HTTP client inside Neovim. Write requests in a .http file and
-- fire them without leaving the editor — handy for Bug Bounty /
-- API testing when Burp or Postman is overkill for a quick check.
-- Note: treesitter.lua already installs the "http" parser, so
-- syntax highlighting for .http files works out of the box.

return {
  {
    "mistweaverco/kulala.nvim",
    ft = { "http", "rest" },
    keys = {
      { "<leader>Rs", function() require("kulala").run() end, desc = "Send Request" },
      { "<leader>Rp", function() require("kulala").jump_prev() end, desc = "Previous Request" },
      { "<leader>Rn", function() require("kulala").jump_next() end, desc = "Next Request" },
      { "<leader>Rb", function() require("kulala").scratchpad() end, desc = "Open Scratchpad" },
      { "<leader>Rt", function() require("kulala").toggle_view() end, desc = "Toggle Body/Headers" },
      { "<leader>Rc", function() require("kulala").copy() end, desc = "Copy as cURL" },
      { "<leader>Ri", function() require("kulala").inspect() end, desc = "Inspect Request" },
    },
    opts = {
      global_keymaps = false, -- we define our own above, avoid surprise overrides
      default_view = "body",
      display_mode = "split", -- response opens in a split, not a floating popup
      split_direction = "vertical",
    },
  },
}
