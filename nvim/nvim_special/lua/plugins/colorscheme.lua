-- colorscheme.lua
-- Stable colorscheme configuration
-- Optimized for CTF, CP, Red Teaming, Pentesting, Networking
-- No flicker. No override. LazyVim-safe.

-- colorscheme.lua
return {
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,
      terminal_colors = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = true },
        functions = { bold = true },
        variables = {},
        types = { bold = true },
      },
      sidebars = { "qf", "help", "terminal", "packer", "neo-tree" },
      on_highlights = function(hl, c)
        -- 1. Diagnostics
        hl.DiagnosticError = { fg = c.red500 }
        hl.DiagnosticWarn  = { fg = c.orange500 }
        hl.DiagnosticInfo  = { fg = c.blue500 }
        hl.DiagnosticHint  = { fg = c.cyan500 }

        -- 2. Health Check
        hl.healthSectionDelim = { fg = c.orange500, bold = true }
        hl.healthError    = { fg = c.red500, bold = true }
        hl.healthWarning  = { fg = c.orange500, bold = true }
        hl.healthSuccess  = { fg = c.green500, bold = true }
        hl.HealthError    = { fg = c.red500, bold = true }
        hl.HealthWarning  = { fg = c.orange500, bold = true }
        hl.HealthSuccess  = { fg = c.green500, bold = true }
        
        -- 3. Security / Logs / UI
        hl.ErrorMsg        = { fg = c.red500, bold = true }
        hl.WarningMsg      = { fg = c.orange500, bold = true }
        hl.CursorLine      = { bg = c.base02 }
        hl.Visual          = { bg = c.base03 }
        hl.Search          = { fg = c.base01, bg = c.yellow500 }
        hl.IncSearch       = { fg = c.base01, bg = c.orange500 }
        hl.LineNr          = { fg = c.base04 }
        hl.CursorLineNr    = { fg = c.yellow500, bold = true }

        -- 4. Floating Windows (Telescope / LSP Hover) Fix for Transparency
        -- Keeps floating windows slightly distinct from the transparent background
        hl.NormalFloat  = { bg = c.bg_float }
        hl.FloatBorder  = { fg = c.blue500, bg = c.bg_float }
      end,
    },
    config = function(_, opts)
      require("solarized-osaka").setup(opts)
      vim.cmd.colorscheme("solarized-osaka")
    end,
  },
}
