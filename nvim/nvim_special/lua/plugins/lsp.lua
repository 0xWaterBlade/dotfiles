-- lsp.lua
-- Optimized for Yusuf (Eng. Joe) | CP & Red Teaming Ready
-- Integrated with blink.cmp and LazyVim internals

return {
  ------------------------------------------------------------
  -- 1. Mason: Tool Management
  ------------------------------------------------------------
  {
    "mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        -- C / C++ (ICPC Core)
        "clangd",
        "codelldb",

        -- Python
        "pyright",
        "debugpy", -- needed by coding.lua's dap.adapters.python

        -- Web & TS (Vtsls is modern replacement for tsserver)
        "vtsls",
        "html-lsp",
        "css-lsp",
        "tailwindcss-language-server",
        "json-lsp",

        -- Shell & Security
        "bash-language-server",
        "shellcheck",
        "shfmt",

        -- Infra & Config
        "yaml-language-server",
        "dockerfile-language-server",
        "terraform-ls",
        "ansible-language-server",

        -- Data & Docs
        "marksman",
        "taplo",
      })
    end,
  },

  ------------------------------------------------------------
  -- 2. LSPConfig: Server Configurations
  ------------------------------------------------------------
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Visual Aids for Diagnostics
      diagnostics = {
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        virtual_text = {
          spacing = 4,
          prefix = "●",
        },
      },
      -- Disable Inlay Hints (Keep UI clean for competitive programming)
      inlay_hints = { enabled = false },
      
      -- Server Specific Settings
      servers = {
        -- C++: Optimized for Speed and CP
        clangd = {
          cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--completion-style=detailed",
            "--header-insertion=never",
            "--fallback-style=llvm",
          },
          root_dir = function(fname)
            return require("lspconfig.util").root_pattern(
              ".clang-format",
              "compile_commands.json",
              "compile_flags.txt",
              ".git"
            )(fname) or vim.uv.cwd() -- Fallback to current directory
          end,
        },

        -- Python
        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = "basic",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
              },
            },
          },
        },

        -- JavaScript/TypeScript (The Modern way)
        vtsls = {},

        -- Infrastructure
        dockerls = {}, -- Correct key for Dockerfile LSP
        terraformls = {},
        ansiblels = {},

        -- Lua: Optimized for Neovim config development
        lua_ls = {
          settings = {
            Lua = {
              runtime = { version = "LuaJIT" },
              diagnostics = { globals = { "vim" } },
              workspace = { checkThirdParty = false },
              format = { enable = false },
            },
          },
        },
      },
      -- Custom setup handling is NOT needed; LazyVim + blink.cmp handle it!
      setup = {},
    },
  },
}