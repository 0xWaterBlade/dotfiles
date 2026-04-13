-- treesitter.lua
-- Optimized for Yusuf (Eng. Joe) | CP & Red Teaming Ready

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)

      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, {
          -- 1. Competitive Programming (CP)
          "c", "cpp", "python", "java", "rust", "go", "cmake",
          
          -- 2. Cybersecurity & Infra
          "bash", "dockerfile", "terraform", "sql", "nginx", "http",
          
          -- 3. Web & Configs
          "html", "css", "javascript", "typescript", "tsx",
          "json", "yaml", "toml", "regex", "gitignore",
          
          -- 4. Documentation (Obsidian style)
          "markdown", "markdown_inline",
        })
      end
      
      opts.highlight = { enable = true }
      opts.indent = { enable = true }
    end,
  },
}
