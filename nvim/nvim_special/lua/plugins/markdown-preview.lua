-- markdown-preview.lua
-- Live browser preview for CTF write-ups and Bug Bounty reports.
-- render-markdown.nvim (already in coding.lua) handles the
-- in-terminal view; this adds a full browser preview that keeps
-- images/screenshots and layout exactly as they'll be published.
-- Requires Node.js/npm to be installed on the system for the
-- one-time build step below.

return {
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = function()
      vim.fn["mkdp#util#install"]()
    end,
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      vim.g.mkdp_theme = "dark"
      vim.g.mkdp_auto_close = false -- keep the browser tab open while you switch buffers
      vim.g.mkdp_refresh_slow = false -- live refresh as you type, not just on save
    end,
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown Preview", ft = "markdown" },
    },
  },
}
