-- keymaps.lua
-- Stable, conflict-free keymaps for CTF, CP, Red Team, Pentesting
-- Fixed: removed a duplicated second half of this file that redefined
-- the same keys, fixed a real conflict on <leader>c (blackhole delete
-- vs "compile C" was silently overwritten), fixed broken require()
-- paths that were pointing at modules that don't exist in this config
-- (they were pcall'd, so they failed 100% silently).

local map = vim.keymap.set
local opts = { noremap = true, silent = true }

------------------------------------------------------------
-- Motion discipline. Safe load
-- NOTE: file lives at lua/craftzdog/discipline.lua (matches the
-- working require("craftzdog.hsl") pattern below). The old
-- require("craftzdog.discipline") pointed at a module that
-- doesn't exist here, so cowboy() never actually ran.
------------------------------------------------------------
pcall(function()
  require("craftzdog.discipline").cowboy()
end)

------------------------------------------------------------
-- Register safety. Do not pollute the unnamed/yank register
------------------------------------------------------------
map({ "n", "v" }, "x", '"_x')
map({ "n", "v" }, "<leader>d", '"_d')
map({ "n", "v" }, "<leader>D", '"_D')
map({ "n", "v" }, "<leader>c", '"_c')
map({ "n", "v" }, "<leader>C", '"_C')

------------------------------------------------------------
-- Color utilities (hex -> hsl)
------------------------------------------------------------
map({ "n", "v" }, "<leader>ch", function()
  require("craftzdog.hsl").replace_hex_with_hsl()
end, { desc = "Convert Hex to HSL" })

------------------------------------------------------------
-- Paste behavior
-- <leader>p   paste last yank   <leader>P   paste before
-- <leader>y   yank to system clipboard   <leader>pp paste from it
------------------------------------------------------------
map("n", "<leader>p", '"0p')
map("n", "<leader>P", '"0P')
map("v", "<leader>p", '"0p')

map({ "n", "v" }, "<leader>y", '"+y', { desc = "Copy to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Copy line to system clipboard" })
map({ "n", "v" }, "<leader>pp", '"+p', { desc = "Paste from system clipboard" })

------------------------------------------------------------
-- Increment / decrement. Do NOT override <C-a> globally
------------------------------------------------------------
map("n", "+", "<C-a>")
map("n", "-", "<C-x>")

------------------------------------------------------------
-- Selection helpers
------------------------------------------------------------
map("n", "<leader>a", "ggVG", { desc = "Select entire document" })

------------------------------------------------------------
-- Line control. No comment continuation
------------------------------------------------------------
map("n", "<leader>o", "o<Esc>^Da", opts)
map("n", "<leader>O", "O<Esc>^Da", opts)

------------------------------------------------------------
-- Jumplist fix
------------------------------------------------------------
map("n", "<leader>oj", "<C-i>", { desc = "Jump Forward" })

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

map("n", "sh", "<C-w>h", { desc = "Go to left window" })
map("n", "sj", "<C-w>j", { desc = "Go to bottom window" })
map("n", "sk", "<C-w>k", { desc = "Go to top window" })
map("n", "sl", "<C-w>l", { desc = "Go to right window" })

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
map("n", "<leader>q", "<cmd>confirm q<cr>", opts)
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
map("n", "<leader>xn", vim.diagnostic.goto_next, { desc = "Next Diagnostic" })
map("n", "<leader>xp", vim.diagnostic.goto_prev, { desc = "Prev Diagnostic" })
map("n", "<leader>xf", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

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
-- Inlay hints toggle
-- Old code called require("craftzdog.lsp").toggleInlayHints(),
-- a module/function that never existed anywhere in this config.
-- Neovim's own vim.lsp.inlay_hint API does the job directly.
------------------------------------------------------------
map("n", "<leader>ih", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
end, { desc = "Toggle Inlay Hints" })

------------------------------------------------------------
-- Autoformat toggle (works with LazyVim's conform.nvim setup,
-- which already checks vim.g.autoformat / vim.b.autoformat)
------------------------------------------------------------
vim.api.nvim_create_user_command("ToggleAutoformat", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify("Autoformat " .. (vim.g.autoformat and "enabled" or "disabled"))
end, {})

------------------------------------------------------------
-- Terminal
------------------------------------------------------------
map("n", "<leader>tt", "<cmd>terminal<cr>", opts)
map("t", "<Esc>", "<C-\\><C-n>", opts)

------------------------------------------------------------
-- Quick execution for scripting languages
-- (C/C++ uses the dedicated Pro Runner below, <leader>x)
------------------------------------------------------------
map("n", "<leader>sh", "<cmd>w<cr><cmd>!bash %<cr>", opts)
map("n", "<leader>py", "<cmd>w<cr><cmd>!python3 %<cr>", opts)
map("n", "<leader>js", "<cmd>w<cr><cmd>!node %<cr>", opts)

------------------------------------------------------------
-- Shell escape
------------------------------------------------------------
map("n", "<leader>!", "<cmd>!<space>", { noremap = true })

------------------------------------------------------------
-- Compile & Run OpenGL project
------------------------------------------------------------
map(
  "n",
  "<leader>ro",
  "<cmd>w | split | terminal g++ % -o %:t:r -lGL -lGLU -lglut && ./%:t:r<CR>i",
  { desc = "Compile & Run OpenGL" }
)

------------------------------------------------------------
-- The Pro Runner: Compile & Run C/C++ (competitive programming)
-- This is now the ONLY C/C++ compile keymap. It used to collide
-- with a plain <leader>c/<leader>cpp mapping defined further down
-- in the file, where the second definition silently won and the
-- blackhole-register <leader>c mapping above was overridden.
------------------------------------------------------------
map("n", "<leader>x", function()
  vim.cmd("silent! write")

  local file_path = vim.fn.expand("%:p")
  local output_bin = vim.fn.expand("%:p:r")
  local file_type = vim.bo.filetype

  local compile_cmd
  if file_type == "cpp" then
    compile_cmd = string.format("g++ -O3 -std=c++17 -DJOE '%s' -o '%s' && '%s'", file_path, output_bin, output_bin)
  elseif file_type == "c" then
    compile_cmd = string.format("gcc -O3 '%s' -o '%s' && '%s'", file_path, output_bin, output_bin)
  else
    vim.notify("Auto-run not configured for: " .. file_type, vim.log.levels.WARN)
    return
  end

  local final_cmd = compile_cmd
    .. "; echo -e '\n------------------\nProcess finished.'; read -n 1 -s -r -p 'Press any key to close...'"

  if Snacks then
    Snacks.terminal.open(final_cmd, {
      win = {
        position = "float",
        border = "rounded",
        title = " 󰄛 Execution Result ",
        title_pos = "center",
        width = 0.8,
        height = 0.8,
      },
    })
  else
    vim.cmd("split | terminal " .. final_cmd)
  end
end, { desc = "Compile & Execute (C++/C)" })
