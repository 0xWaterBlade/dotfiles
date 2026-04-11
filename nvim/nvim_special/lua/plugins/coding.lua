-- Neovim Debugger (DAP) – FINAL STABLE
-- Zero mouse. Vim-style. CTF / CP / Pentest ready.

return{
  {
    'xeluxee/competitest.nvim',
  dependencies = 'MunifTanjim/nui.nvim',
  keys = {
    { '<leader>rc', '<cmd>CompetiTest receive contest<CR>', desc = 'Receive Contest' },
    { '<leader>rp', '<cmd>CompetiTest receive problem<CR>', desc = 'Receive Problem' },
    { '<leader>ra', '<cmd>CompetiTest add_testcase<CR>', desc = 'Add Testcase' },
    { '<leader>re', '<cmd>CompetiTest edit_testcase<CR>', desc = 'Edit Testcase' },
    { '<leader>rr', '<cmd>CompetiTest run<CR>', desc = 'Run Code' },
    { '<leader>rd', '<cmd>CompetiTest delete_testcase<CR>', desc = 'Delete Testcase' },
    { '<leader>rt', '<cmd>CompetiTest show_ui<CR>', desc = 'Show Testcases UI' }, -- Shortcut to toggle testcases UI
  },
  config = function()
    require('competitest').setup({
      local_config_file_name = ".competitest.lua",
      
      -- 1. Files and templates configuration
      received_files_extension = "cpp",
      template_file = {
        cpp = vim.fn.expand("~/.config/nvim/template/CPP.cpp"),
      },
      evaluate_template_modifiers = true,
      
      -- 2. Directories organization for contests and problems
      received_problems_path = "$(HOME)/Competitive Programming/$(JUDGE)/$(CONTEST)/$(PROBLEM).$(FEXT)",
      received_contests_directory = "$(HOME)/Competitive Programming/$(JUDGE)/$(CONTEST)",
      received_contests_problems_path = "$(PROBLEM).$(FEXT)",

      -- 3. Clean workspace: Use a single hidden file for all testcases instead of cluttering the folder
      testcases_use_single_file = true, 

      -- 4. UI Configuration
      testcases_ui = {
        view = "split", -- Opens testcases in a split window. Can be changed to "popup"
        viewer = {
          width = 0.8,
          height = 0.8,
          show_nu = true,
          show_rnu = false,
        }
      },

      -- 5. Enhanced template preprocessing (Fixed Regex and added nil protection)
      template_preprocess = function(content, info)
        local res = content
        -- Correctly escaped Regex to work flawlessly with Lua and prevent crashes
        res = res:gsub("%$%(CONTEST%)", info.contest or "Unknown Contest")
        res = res:gsub("%$%(JUDGE%)", info.judge or "Unknown Judge")
        res = res:gsub("%$%(URL%)", info.url or "Unknown URL")
        res = res:gsub("%$%(DATE%)", os.date("%Y-%m-%d %H:%M:%S"))
        res = res:gsub("%$%(TIMELIM%)", (info.time_limit and (info.time_limit .. " ms")) or "N/A")
        res = res:gsub("%$%(MEMLIM%)", (info.memory_limit and (info.memory_limit .. " MB")) or "N/A")
        return res
      end,

      -- 6. Ultimate compile commands for C++ (Added strict flags to catch bugs early)
      compile_command = {
        cpp = {
          exec = 'g++',
          args = { 
            '-std=c++20', 
            '-DJOE',      -- Activates your specific debugging macros
            '-O3',        -- Maximum execution speed
            '-Wall',      -- Show basic warnings
            '-Wextra',    -- Show extra warnings
            '-Wshadow',   -- Highly recommended for CP: warns if a local variable shadows another
            '$(FNAME)', 
            '-o', 
            '$(FNOEXT)' 
          },
        },
      },
      run_command = {
        cpp = { exec = "./$(FNOEXT)" },
      },
    })
  end,
},
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      ------------------------------------------------------------------
      -- DAP UI
      ------------------------------------------------------------------
      dapui.setup({
        layouts = {
          {
            elements = {
              { id = "scopes", size = 0.35 },
              { id = "breakpoints", size = 0.15 },
              { id = "stacks", size = 0.25 },
              { id = "watches", size = 0.25 },
            },
            size = 40,
            position = "left",
          },
          {
            elements = {
              "repl",
              "console",
            },
            size = 10,
            position = "bottom",
          },
        },
        controls = { enabled = false },
      })

      dap.listeners.after.event_initialized["dapui"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui"] = function()
        dapui.close()
      end

      ------------------------------------------------------------------
      -- Keymaps (Leader = Space)
      ------------------------------------------------------------------
      local map = vim.keymap.set
      local opts = { silent = true }

      map("n", "<leader>db", dap.toggle_breakpoint, opts)
      map("n", "<leader>dB", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, opts)

      map("n", "<leader>dc", dap.continue, opts)
      map("n", "<leader>dn", dap.step_over, opts)
      map("n", "<leader>di", dap.step_into, opts)
      map("n", "<leader>do", dap.step_out, opts)
      map("n", "<leader>dq", dap.terminate, opts)

      map("n", "<leader>dr", dap.repl.open, opts)
      map("n", "<leader>dl", dap.run_last, opts)

      map("n", "<leader>du", dapui.toggle, opts)
      map("n", "<leader>dh", function()
        dapui.eval(nil, { enter = true })
      end, opts)

      ------------------------------------------------------------------
      -- C / C++ / Rust (gdb via lldb-vscode)
      ------------------------------------------------------------------
      dap.adapters.codelldb = {
        type = 'server',
        port = "${port}",
        executable = {
          command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
          args = {"--port", "${port}"},
        }
      }

      dap.configurations.cpp = {
        {
          name = "Launch (C/C++)",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.expand('%:p:r')
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
          args = {},
        },
      }
      dap.configurations.c = dap.configurations.cpp
      dap.configurations.rust = dap.configurations.cpp

      ------------------------------------------------------------------
      -- Python (debugpy)
      ------------------------------------------------------------------
      dap.adapters.python = {
        type = "executable",
        command = "python3",
        args = { "-m", "debugpy.adapter" },
      }

      dap.configurations.python = {
        {
          type = "python",
          request = "launch",
          name = "Launch file",
          program = "${file}",
          pythonPath = function()
            return "python3"
          end,
        },
      }

      ------------------------------------------------------------------
      -- Visual signs
      ------------------------------------------------------------------
      vim.fn.sign_define("DapBreakpoint", {
        text = "●",
        texthl = "Error",
        linehl = "",
        numhl = "",
      })

      vim.fn.sign_define("DapStopped", {
        text = "▶",
        texthl = "String",
        linehl = "Visual",
        numhl = "",
      })
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { 
      'nvim-treesitter/nvim-treesitter', 
      'nvim-tree/nvim-web-devicons' 
    },
    ft = { "markdown", "markdown.mdx" },
    opts = {
      heading = {
        sign = false,
        icons = { '󰲡 ', '󰲣 ', '󰲥 ', '󰲧 ', '󰲩 ', '󰲫 ' },
        backgrounds = {
          'RenderMarkdownH1Bg',
          'RenderMarkdownH2Bg',
          'RenderMarkdownH3Bg',
          'RenderMarkdownH4Bg',
          'RenderMarkdownH5Bg',
          'RenderMarkdownH6Bg',
        },
      },
      code = {
        sign = false,
        width = 'block',
        right_pad = 1,
      },
      bullet = {
        icons = { '•', '◦', '◆', '◇' },
      },
      checkbox = {
        unchecked = { icon = '󰄱 ' },
        checked = { icon = '󰱒 ' },
      },
    },
  },
}
