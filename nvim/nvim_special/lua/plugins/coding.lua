-- code.lua
-- Optimized for Yusuf (Eng. Joe) | CP, DAP, & Markdown Mastery
-- No mouse. Pure performance.

return {
  ------------------------------------------------------------
  -- 1. CompetiTest: Competitive Programming Beast
  ------------------------------------------------------------
  {
    "xeluxee/competitest.nvim",
    dependencies = "MunifTanjim/nui.nvim",
    keys = {
      { "<leader>rc", "<cmd>CompetiTest receive contest<CR>", desc = "Receive Contest" },
      { "<leader>rp", "<cmd>CompetiTest receive problem<CR>", desc = "Receive Problem" },
      { "<leader>rr", "<cmd>CompetiTest run<CR>", desc = "Run Code" },
      { "<leader>ra", "<cmd>CompetiTest add_testcase<CR>", desc = "Add Testcase" },
      { "<leader>re", "<cmd>CompetiTest edit_testcase<CR>", desc = "Edit Testcase" },
      { "<leader>rd", "<cmd>CompetiTest delete_testcase<CR>", desc = "Delete Testcase" },
      { "<leader>rt", "<cmd>CompetiTest show_ui<CR>", desc = "Show Results UI" },
    },
    config = function()
      require("competitest").setup({
        local_config_file_name = ".competitest.lua",
        received_files_extension = "cpp",

        received_problems_prompt_path = false,
        received_contests_prompt_directory = false,
        received_contests_prompt_extension = false,
        prompt_for_file_creation = false,
        open_received_contests = true,

        template_file = {
          cpp = vim.fn.expand("~/.config/nvim/template/CPP.cpp"),
        },
        evaluate_template_modifiers = true,
        received_contests_directory = function(task)
          local home = vim.fn.expand("~")
          local judge, contest = task.group:match("^(.-) %- (.*)$")
          judge = judge or task.group
          contest = contest or task.group
          
          -- Name cleaning
          judge = judge:gsub('[\\/:*?"<>|]', '_')
          contest = contest:gsub('[\\/:*?"<>|]', '_')
          
          return string.format("%s/Competitive Programming/%s/%s", home, judge, contest)
        end,

	-- 🔥 New: Control over problem names 'inside' the full contest
        received_contests_problems_path = function(task, file_extension)
          local contest_id = ""
          if task.url then
            contest_id = task.url:match("contests?/(%w+)") or task.url:match("problemset/problem/(%w+)") or ""
          end
          local safe_name = task.name:gsub('[\\/:*?"<>|]', '_')
          
          return string.format("%s%s.%s", contest_id, safe_name, file_extension)
        end,
        
        -- Custom Function for full control over the file name
        received_problems_path = function(task, file_extension)
          local home = vim.fn.expand("~")
          
          -- 1. Extract the Judge's name and the contest so we can keep your folder order
          local judge, contest = task.group:match("^(.-) %- (.*)$")
          judge = judge or task.group
          contest = contest or task.group

	    -- 🔥 New: Cleaning folder names of any forbidden characters (like ||) and changing them to _
          judge = judge:gsub('[\\/:*?"<>|]', '_')
          contest = contest:gsub('[\\/:*?"<>|]', '_')
          
          -- 2. Extract the contest number (Contest ID) from the link (supports Codeforces Contests, Problemset, and AtCoder)
          local contest_id = ""
          if task.url then
            contest_id = task.url:match("contests?/(%w+)") or task.url:match("problemset/problem/(%w+)") or ""
          end
          
          -- 3. Clean the problem name from any characters that might prevent Windows/Linux from saving the file (like / or ?).
          local safe_name = task.name:gsub('[\\/:*?"<>|]', '_')
          
          -- 4. Building the final path and name
          -- Result: ~/Competitive Programming/Codeforces/Problemset/1030A. In Search of an Easy Problem.cpp
          return string.format("%s/Competitive Programming/%s/%s/%s%s.%s", 
            home, judge, contest, contest_id, safe_name, file_extension)
        end,
        testcases_use_single_file = true,

        
        -- Better UI for testcases
        testcases_ui = {
          view = "split",
          viewer = { width = 0.8, height = 0.8, show_nu = true },
        },

        -- Compile commands with JOE debugging macro
        compile_command = {
          cpp = {
            exec = "g++",
            args = { "-std=c++20", "-DJOE", "-O3", "-Wall", "-Wextra", "-Wshadow", "$(FNAME)", "-o", "$(FNOEXT)" },
          },
        },
        run_command = { cpp = { exec = "./$(FNOEXT)" } },
      })
      ------------------------------------------------------------
      -- ⚡ Neovim Sniper: The ultimate fix for 12-hour format
      ------------------------------------------------------------
      vim.api.nvim_create_autocmd({ "BufEnter" }, {
        pattern = "*.cpp",
        callback = function()
          local buf = vim.api.nvim_get_current_buf()
          local lines = vim.api.nvim_buf_get_lines(buf, 0, 15, false)
          
          for i, line in ipairs(lines) do
            if line:match("{{DATE}}") then
              local new_line = line:gsub("{{DATE}}", os.date("%d/%m/%Y @ %I:%M:%S %p"))
              vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { new_line })
              vim.cmd("silent! write")
              break
            end
          end
        end,
      })
    end,
  },

  ------------------------------------------------------------
  -- 2. DAP: The Professional Debugger
  ------------------------------------------------------------
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text", -- IMPORTANT: Shows variable values inline
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      require("nvim-dap-virtual-text").setup({})

      dapui.setup()

      -- Auto-open UI when debugging starts
      dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui"] = function() dapui.close() end

      -- C++ / Rust Adapter (using codelldb from Mason)
      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = {
          command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
          args = { "--port", "${port}" },
        },
      }

      dap.configurations.cpp = {
        {
          name = "Launch (C/C++)",
          type = "codelldb",
          request = "launch",
          program = function() return vim.fn.expand("%:p:r") end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
          args = {},
        },
      }
      dap.configurations.c = dap.configurations.cpp

      -- Python Adapter
      dap.adapters.python = {
        type = "executable",
        command = "python3",
        args = { "-m", "debugpy.adapter" },
      }

      -- Was missing entirely: without a launch configuration,
      -- dap.continue() on a .py file has nothing to run.
      dap.configurations.python = {
        {
          type = "python",
          request = "launch",
          name = "Launch file",
          program = "${file}",
          console = "integratedTerminal",
          pythonPath = function()
            return "python3"
          end,
        },
      }

      -- Visual signs for Breakpoints (Hacker Style)
      vim.fn.sign_define("DapBreakpoint", { text = "󰏃", texthl = "DiagnosticError" })
      vim.fn.sign_define("DapStopped", { text = "󰁕", texthl = "DiagnosticInfo" })
    end,
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Continue (Start)" },
      { "<leader>dn", function() require("dap").step_over() end, desc = "Step Over (Next)" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
      { "<leader>dq", function() require("dap").terminate() end, desc = "Terminate Debug" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle Debug UI" },
    },
  },

  ------------------------------------------------------------
  -- 3. Render-Markdown: Obsidian Experience in Neovim
  ------------------------------------------------------------
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown", "markdown.mdx" },
    opts = {
      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
      },
      code = {
        sign = false,
        width = "block",
        right_pad = 2,
      },

      callout = {
        note = { raw = '[!NOTE]', rendered = '󰋽 Note', highlight = 'RenderMarkdownInfo' },
        todo = { raw = '[!TODO]', rendered = '󰄱 Todo', highlight = 'RenderMarkdownWarn' },
        warning = { raw = '[!WARNING]', rendered = ' Warning', highlight = 'RenderMarkdownWarn' },
      },
      checkbox = {
        unchecked = { raw = '[ ]', rendered = '󰄱 ', highlight = 'RenderMarkdownUnchecked' },
        checked = { raw = '[x]', rendered = '󰱒 ', highlight = 'RenderMarkdownChecked' },
      },
    },
  },
  ------------------------------------------------------------
  -- 4. Rainbow Delimiters: Colored Brackets
  ------------------------------------------------------------
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = "VeryLazy", -- So it doesn't affect the speed of opening the editor
    config = function()
      -- These are the colors that the add-on will use in order
      local rainbow_delimiters = require("rainbow-delimiters")
      
      vim.g.rainbow_delimiters = {
        strategy = {
          [""] = rainbow_delimiters.strategy["global"],
          vim = rainbow_delimiters.strategy["local"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },
}