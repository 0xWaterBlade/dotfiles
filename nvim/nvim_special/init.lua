------------------------------------------------------------
-- init.lua
-- Entry point for Neovim configuration
-- CTF / CP / Red Team / Pentesting / Networking ready
------------------------------------------------------------

------------------------------------------------------------
-- Early safety guards
-- This explicit prepend turned out to matter on this machine:
-- :checkhealth showed nvim-treesitter's parser install directory
-- (~/.local/share/nvim/site) missing from 'runtimepath' when this
-- line was removed and only the stdpath("data")-based append below
-- was kept. Restored it, and it now needs to run before
-- vim.loader.enable() so the loader picks it up from the start.
------------------------------------------------------------
vim.opt.runtimepath:prepend(vim.fn.stdpath("data") .. "/site")

------------------------------------------------------------
-- Fast startup (Lua module loader)
------------------------------------------------------------
if vim.loader then
  vim.loader.enable()
end

vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim-python/bin/python")
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Disable built-in plugins that cause slowdown or conflicts
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_matchit = 1
vim.g.loaded_matchparen = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_gzip = 1

------------------------------------------------------------
-- Safe debug utilities
------------------------------------------------------------
-- Provide dd() only if debug module exists
local function safe_dd(...)
  local ok, dbg = pcall(require, "util.debug")
  if not ok or type(dbg.dump) ~= "function" then
    return
  end
  dbg.dump(...)
end

-- Expose debug helpers without crashing Neovim
_G.dd = safe_dd

-- Make :lua print() route to safe inspector
vim.print = safe_dd

------------------------------------------------------------
-- Better error visibility during startup
------------------------------------------------------------
local function safe_require(mod)
  local ok, err = pcall(require, mod)
  if not ok then
    vim.schedule(function()
      vim.notify(
        ("Failed loading %s\n%s"):format(mod, err),
        vim.log.levels.ERROR,
        { title = "init.lua" }
      )
    end)
  end
end

------------------------------------------------------------
-- Core bootstrap (Lazy.nvim)
------------------------------------------------------------
safe_require("config.lazy")

------------------------------------------------------------
-- Final sanity checks
------------------------------------------------------------
-- Ensure filetype detection is on
vim.cmd.filetype("plugin indent on")

-- Ensure syntax highlighting fallback
vim.cmd.syntax("enable")

------------------------------------------------------------
------------------------------------------------------------
-- WSL clipboard bridge (only applies when actually running under WSL)
------------------------------------------------------------
if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = 'WslClipboard',
    copy = {
      ["+"] = 'clip.exe',
      ["*"] = 'clip.exe',
    },
    paste = {
      ["+"] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
      ["*"] = 'powershell.exe -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
    },
    cache_enabled = 0,
  }
end