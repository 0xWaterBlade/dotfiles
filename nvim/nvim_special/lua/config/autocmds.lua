-- autocmds.lua
-- Stable, defensive, competition-ready autocmds
-- Works with LazyVim and custom configs
-- No conflicts. No duplicates. No surprises.

local api = vim.api

------------------------------------------------------------
-- Helper. Safe augroup creator
------------------------------------------------------------
local function augroup(name)
  return api.nvim_create_augroup("user_" .. name, { clear = true })
end

------------------------------------------------------------
-- Insert mode hygiene
------------------------------------------------------------
api.nvim_create_autocmd("InsertLeave", {
  group = augroup("insert_cleanup"),
  callback = function()
    if vim.o.paste then
      vim.o.paste = false
    end
  end,
})

------------------------------------------------------------
-- Conceal control
-- Avoid hidden characters in security and config files.
-- markdown/md are deliberately NOT in this list: options.lua sets
-- conceallevel = 2 globally specifically so render-markdown.nvim can
-- hide markdown syntax markers. Including them here silently forced
-- conceallevel back to 0 on every markdown buffer, undoing that.
------------------------------------------------------------
api.nvim_create_autocmd("FileType", {
  group = augroup("conceal_control"),
  pattern = {
    "json",
    "jsonc",
    "yaml",
    "yml",
    "toml",
    "conf",
    "ini",
    "env",
  },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

------------------------------------------------------------
-- Large file protection
-- Prevent freezes during CTF / log analysis
------------------------------------------------------------
api.nvim_create_autocmd("BufReadPre", {
  group = augroup("large_file"),
  callback = function(args)
    local ok, stats = pcall(vim.loop.fs_stat, args.file)
    if not ok or not stats then
      return
    end

    if stats.size > 2 * 1024 * 1024 then
      vim.opt_local.swapfile = false
      vim.opt_local.undofile = false
      vim.opt_local.syntax = "off"
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.lazyredraw = true
    end
  end,
})

------------------------------------------------------------
-- Binary / unknown file safety
------------------------------------------------------------
api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("binary_guard"),
  callback = function()
    if vim.bo.filetype == "" then
      vim.bo.binary = false
      vim.opt_local.wrap = false
    end
  end,
})

------------------------------------------------------------
-- Auto filetype detection for security / networking
-- *.env deliberately excluded: options.lua's vim.filetype.add already
-- maps env -> "sh" (so bash-language-server/shellcheck/shfmt apply to
-- .env files). This autocmd used to run afterwards and force it back
-- to "conf", silently overriding that and losing LSP/lint coverage.
------------------------------------------------------------
api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("custom_filetypes"),
  pattern = {
    "*.conf",
    "*.cfg",
    "*.cnf",
    "*.service",
    "*.timer",
    "*.mount",
    "*.socket",
  },
  callback = function()
    vim.bo.filetype = "conf"
  end,
})

api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = augroup("script_filetypes"),
  pattern = {
    "*.ps1",
    "*.psm1",
  },
  callback = function()
    vim.bo.filetype = "powershell"
  end,
})

------------------------------------------------------------
-- Networking / log files
------------------------------------------------------------
api.nvim_create_autocmd("FileType", {
  group = augroup("logs"),
  pattern = {
    "log",
    "messages",
    "syslog",
  },
  callback = function()
    vim.opt_local.wrap = false
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

------------------------------------------------------------
-- Terminal behavior
------------------------------------------------------------
api.nvim_create_autocmd("TermOpen", {
  group = augroup("terminal"),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.cmd("startinsert")
  end,
})

------------------------------------------------------------
-- Auto reload files changed outside Neovim
------------------------------------------------------------
api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = augroup("autoread"),
  callback = function()
    if vim.o.buftype == "" then
      vim.cmd("checktime")
    end
  end,
})

------------------------------------------------------------
-- Trailing whitespace warning
-- Do NOT auto-delete. Safe for exploits and payloads
-- Uses a namespace + nvim_buf_clear_namespace so repeated saves
-- don't stack up unbounded matches (the old matchadd() version
-- added a brand new match on every single write and never
-- cleared previous ones).
------------------------------------------------------------
local trailing_ns = api.nvim_create_namespace("user_trailing_whitespace")

api.nvim_create_autocmd("BufWritePre", {
  group = augroup("whitespace_warn"),
  callback = function(args)
    if vim.bo[args.buf].filetype == "markdown" then
      return
    end

    api.nvim_buf_clear_namespace(args.buf, trailing_ns, 0, -1)

    for i, line in ipairs(api.nvim_buf_get_lines(args.buf, 0, -1, false)) do
      local s = line:find("%s+$")
      if s then
        api.nvim_buf_add_highlight(args.buf, trailing_ns, "ErrorMsg", i - 1, s - 1, -1)
      end
    end
  end,
})

------------------------------------------------------------
-- Restore cursor position
------------------------------------------------------------
api.nvim_create_autocmd("BufReadPost", {
  group = augroup("restore_cursor"),
  callback = function()
    local row, _ = unpack(vim.api.nvim_buf_get_mark(0, '"'))
    if row > 1 and row <= vim.api.nvim_buf_line_count(0) then
      pcall(vim.api.nvim_win_set_cursor, 0, { row, 0 })
    end
  end,
})

------------------------------------------------------------
-- Force Diagnostic & Health colors (The Nuclear Option)
------------------------------------------------------------
local function set_ui_colors()
  local highlights = {
    -- Diagnostics (In-code)
    DiagnosticError = { fg = "#db4b4b", bold = true },
    DiagnosticWarn  = { fg = "#e0af68", bold = true },
    DiagnosticInfo  = { fg = "#0db9d7" },
    DiagnosticHint  = { fg = "#1abc9c" },
    
    -- Health Check (Lowercase version)
    healthError   = { fg = "#db4b4b", bold = true },
    healthWarning = { fg = "#e0af68", bold = true },
    healthSuccess = { fg = "#9ece6a", bold = true },

    -- Health Check (Uppercase version - common in newer themes)
    HealthError   = { fg = "#db4b4b", bold = true },
    HealthWarning = { fg = "#e0af68", bold = true },
    HealthSuccess = { fg = "#9ece6a", bold = true },
  }

  for group, opts in pairs(highlights) do
    -- Force set colors and clear any background that might be washing them out
    opts.bg = "NONE"
    vim.api.nvim_set_hl(0, group, opts)
  end
end

-- Run immediately
set_ui_colors()

-- Re-run on any color scheme change to ensure our colors WIN
api.nvim_create_autocmd("ColorScheme", {
  group = augroup("diagnostic_colors"),
  pattern = "*",
  callback = set_ui_colors,
})

------------------------------------------------------------
-- End of file
------------------------------------------------------------