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
      { "<leader>rt", "<cmd>CompetiTest show_ui<CR>", desc = "Show Testcases UI" },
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
        received_problems_path = "$(HOME)/Competitive Programming/$(JUDGE)/$(CONTEST)/$(PROBLEM).$(FEXT)",
        received_contests_directory = "$(HOME)/Competitive Programming/$(JUDGE)/$(CONTEST)",
        testcases_use_single_file = true,

        ------------------------------------------------------------
        -- 5. Template Preprocessing (Time Format 12h Fix)
        ------------------------------------------------------------
        template_preprocess = function(content, info)
          local res = content
          res = res:gsub("%$%(CONTEST%)", info.contest or "Unknown Contest")
          res = res:gsub("%$%(JUDGE%)", info.judge or "Unknown Judge")
          res = res:gsub("%$%(URL%)", info.url or "Unknown URL")
          res = res:gsub("%$%(DATE%)", os.date("%d/%m/%Y @ %I:%M:%S %p"))
          res = res:gsub("%$%(TIMELIM%)", (info.time_limit and (info.time_limit .. " ms")) or "N/A")
          res = res:gsub("%$%(MEMLIM%)", (info.memory_limit and (info.memory_limit .. " MB")) or "N/A")
          return res
        end,
        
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
}
