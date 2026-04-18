-- keymaps.lua
-- Stable, conflict-free keymaps for CTF, CP, Red Team, Pentesting
-- Defensive requires. No overrides of core motions. No duplication.

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

------------------------------------------------------------
-- Discipline. Safe load
------------------------------------------------------------
pcall(function()
  require("craftzdog.discipline").cowboy()
end)

------------------------------------------------------------
-- Register safety. Do not pollute registers
------------------------------------------------------------
map("n", "x", '"_x')
map("v", "x", '"_x')

map("n", "<leader>d", '"_d')
map("n", "<leader>D", '"_D')
map("v", "<leader>d", '"_d')
map("v", "<leader>D", '"_D')
vim.keymap.set({ "n", "v" }, "<leader>ch", function() require("plugins.hsl").replace_hex_with_hsl() end, { desc = "Convert Hex to HSL" })
vim.keymap.set("n", "<leader>ro", "<cmd>w | split | terminal g++ % -o %:t:r -lGL -lGLU -lglut && ./%:t:r<CR>i", { desc = "Compile & Run OpenGL" })
map("n", "<leader>c", '"_c')
map("n", "<leader>C", '"_C')
map("v", "<leader>c", '"_c')
map("v", "<leader>C", '"_C')

------------------------------------------------------------
-- Paste behavior
-- <leader>p   paste last yank
-- <leader>P   paste before
-- <leader>y   system clipboard
------------------------------------------------------------
map("n", "<leader>p", '"0p')
map("n", "<leader>P", '"0P')
map("v", "<leader>p", '"0p')

map({ "n", "v" }, "<leader>y", '"+y')
map("n", "<leader>Y", '"+Y')
map({ "n", "v" }, "<leader>pp", '"+p')

------------------------------------------------------------
-- Increment / decrement
-- Do NOT override <C-a> globally. Safe keys only
------------------------------------------------------------
map("n", "+", "<C-a>")
map("n", "-", "<C-x>")

------------------------------------------------------------
-- Selection helpers
------------------------------------------------------------
map("n", "<leader>a", "ggVG", opts)

------------------------------------------------------------
-- Line control. No comment continuation
------------------------------------------------------------
map("n", "<leader>o", "o<Esc>^Da", opts)
map("n", "<leader>O", "O<Esc>^Da", opts)

------------------------------------------------------------
-- Jumplist fix
------------------------------------------------------------
map("n", "<C-m>", "<C-i>", opts)

------------------------------------------------------------
-- Tabs
------------------------------------------------------------
map("n", "te", "<cmd>tabedit<cr>", opts)
map("n", "<Tab>", "<cmd>tabnext<cr>", opts)
map("n", "<S-Tab>", "<cmd>tabprev<cr>", opts)

------------------------------------------------------------
-- Window management
------------------------------------------------------------
map("n", "ss", "<cmd>split<cr>", opts)
map("n", "sv", "<cmd>vsplit<cr>", opts)

map("n", "sh", "<C-w>h", opts)
map("n", "sj", "<C-w>j", opts)
map("n", "sk", "<C-w>k", opts)
map("n", "sl", "<C-w>l", opts)

map("n", "<C-w><Left>", "<C-w><", opts)
map("n", "<C-w><Right>", "<C-w>>", opts)
map("n", "<C-w><Up>", "<C-w>+", opts)
map("n", "<C-w><Down>", "<C-w>-", opts)

------------------------------------------------------------
-- Buffers
------------------------------------------------------------
map("n", "<leader>bn", "<cmd>bnext<cr>", opts)
map("n", "<leader>bp", "<cmd>bprev<cr>", opts)
map("n", "<leader>bd", "<cmd>bdelete<cr>", opts)

------------------------------------------------------------
-- Files
------------------------------------------------------------
map("n", "<leader>w", "<cmd>w<cr>", opts)
map("n", "<leader>q", "<cmd>q<cr>", opts)
map("n", "<leader>Q", "<cmd>qa!<cr>", opts)
map("n", "<leader>e", "<cmd>e .<cr>", opts)

------------------------------------------------------------
-- Search hygiene
------------------------------------------------------------
map("n", "<Esc>", "<cmd>nohlsearch<cr>", opts)
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

------------------------------------------------------------
-- Diagnostics
------------------------------------------------------------
map("n", "<leader>dn", vim.diagnostic.goto_next, opts)
map("n", "<leader>dp", vim.diagnostic.goto_prev, opts)
map("n", "<leader>df", vim.diagnostic.open_float, opts)
map("n", "<leader>dl", vim.diagnostic.setloclist, opts)

------------------------------------------------------------
-- LSP core. No plugin assumptions
------------------------------------------------------------
map("n", "gd", vim.lsp.buf.definition, opts)
map("n", "gD", vim.lsp.buf.declaration, opts)
map("n", "gr", vim.lsp.buf.references, opts)
map("n", "gi", vim.lsp.buf.implementation, opts)
map("n", "K", vim.lsp.buf.hover, opts)
map("n", "<leader>rn", vim.lsp.buf.rename, opts)
map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
map("n", "<leader>f", function()
  vim.lsp.buf.format({ async = true })
end, opts)

------------------------------------------------------------
-- Optional helpers. Safe requires
------------------------------------------------------------
map("n", "<leader>r", function()
  pcall(function()
    require("craftzdog.hsl").replaceHexWithHSL()
  end)
end, opts)

map("n", "<leader>i", function()
  pcall(function()
    require("craftzdog.lsp").toggleInlayHints()
  end)
end, opts)

vim.api.nvim_create_user_command("ToggleAutoformat", function()
  pcall(function()
    require("craftzdog.lsp").toggleAutoformat()
  end)
end, {})

------------------------------------------------------------
-- Terminal
------------------------------------------------------------
map("n", "<leader>tt", "<cmd>terminal<cr>", opts)
map("t", "<Esc>", "<C-\\><C-n>", opts)

------------------------------------------------------------
-- Quick execution. Safe defaults
------------------------------------------------------------
map("n", "<leader>sh", "<cmd>w<cr><cmd>!bash %<cr>", opts)
map("n", "<leader>py", "<cmd>w<cr><cmd>!python3 %<cr>", opts)
map("n", "<leader>js", "<cmd>w<cr><cmd>!node %<cr>", opts)
map("n", "<leader>c", "<cmd>w<cr><cmd>!gcc % -o %:r && ./%:r<cr>", opts)
map("n", "<leader>cpp", "<cmd>w<cr><cmd>!g++ -std=gnu++20 % -O2 -o %:r && ./%:r<cr>", opts)

------------------------------------------------------------
-- Shell escape
------------------------------------------------------------
map("n", "<leader>!", "<cmd>!<space>", { noremap = true })

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

------------------------------------------------------------
-- 1. Register & Clipboard Safety
------------------------------------------------------------
-- Send deleted characters/lines to the blackhole register (don't overwrite paste buffer)
map({ "n", "v" }, "x", '"_x')
map({ "n", "v" }, "<leader>d", '"_d')

-- System Clipboard interaction
map({ "n", "v" }, "<leader>y", '"+y', { desc = "Copy to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Copy line to system clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

------------------------------------------------------------
-- 2. Navigation & Window Management
------------------------------------------------------------
-- Quick Select All
map("n", "<leader>a", "ggVG", { desc = "Select entire document" })

-- Better split navigation
map("n", "sh", "<C-w>h", { desc = "Go to left window" })
map("n", "sj", "<C-w>j", { desc = "Go to bottom window" })
map("n", "sk", "<C-w>k", { desc = "Go to top window" })
map("n", "sl", "<C-w>l", { desc = "Go to right window" })

-- Fast Tab switching
map("n", "<Tab>", "<cmd>tabnext<cr>", { desc = "Next tab" })
map("n", "<S-Tab>", "<cmd>tabprev<cr>", { desc = "Previous tab" })

------------------------------------------------------------
-- 3. File Control
------------------------------------------------------------
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save current file" })
map("n", "<leader>q", "<cmd>confirm q<cr>", { desc = "Quit current window" })

------------------------------------------------------------
-- 4. [The Pro Runner] Compile and Run C++/C
------------------------------------------------------------
map("n", "<leader>x", function()
  -- Ensure the file is saved before execution
  vim.cmd("silent! write")

  -- Define file paths and variables
  local file_path = vim.fn.expand("%:p")        -- Full path (e.g. /home/yusuf/test.cpp)
  local output_bin = vim.fn.expand("%:p:r")     -- Path without extension (e.g. /home/yusuf/test)
  local file_type = vim.bo.filetype             -- Determine if it's 'c' or 'cpp'
  
  local compile_cmd = ""

  -- Construct command based on file type
  if file_type == "cpp" then
    -- Optimized for CP: C++17, O3 speed, and JOE macro enabled
    compile_cmd = string.format("g++ -O3 -std=c++17 -DJOE '%s' -o '%s' && '%s'", file_path, output_bin, output_bin)
  elseif file_type == "c" then
    compile_cmd = string.format("gcc -O3 '%s' -o '%s' && '%s'", file_path, output_bin, output_bin)
  else
    vim.notify("Auto-run not configured for: " .. file_type, vim.log.levels.WARN)
    return
  end

  -- Add a pause and clear formatting for the terminal UI
  local final_cmd = compile_cmd .. "; echo -e '\n------------------\nProcess finished.'; read -n 1 -s -r -p 'Press any key to close...'"

  -- Execute using Snacks Floating Terminal for a clean UI
  if Snacks then
    Snacks.terminal.open(final_cmd, {
      win = {
        position = "float",
        border = "rounded",
        title = " 󰄛 Execution Result (Joe's Environment) ",
        title_pos = "center",
        width = 0.8,
        height = 0.8,
      },
    })
  else
    -- Standard split terminal fallback
    vim.cmd("split | terminal " .. final_cmd)
  end
end, { desc = "Compile & Execute (C++/C)" })
