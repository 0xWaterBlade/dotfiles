-- debug.lua
-- Safe debugging helpers for Neovim | Optimized for Eng. Joe
-- CTF / CP / Red Team / Pentesting friendly
-- No globals. No crashes. No leaks.

local M = {}

-- Use the modern UV library
local uv = vim.uv or vim.loop

------------------------------------------------------------
-- Internal helpers
------------------------------------------------------------
local function safe_notify(msg, title, level)
  pcall(vim.notify, msg, level or vim.log.levels.INFO, {
    title = title or "Debug",
    render = "wrapped-compact", -- Fits your UI theme
  })
end

-- Helper to format bytes to human-readable string
local function format_bytes(bytes)
  if bytes < 1024 then return bytes .. " B" end
  if bytes < 1048576 then return string.format("%.2f KB", bytes / 1024) end
  return string.format("%.2f MB", bytes / 1048576)
end

------------------------------------------------------------
-- Get caller location safely
------------------------------------------------------------
function M.get_loc()
  local level = 3
  while true do
    local info = debug.getinfo(level, "S")
    if not info then break end
    if info.what == "Lua" and info.source and not info.source:match("vim/env") then
      local src = info.source:gsub("^@", "")
      src = uv.fs_realpath(src) or src
      return string.format("%s:%d", src, info.currentline or 0)
    end
    level = level + 1
  end
  return "unknown"
end

------------------------------------------------------------
-- Trace: Visual Stack Trace for Red Teaming Scripts
------------------------------------------------------------
function M.trace()
  local trace = debug.traceback("Stack Trace", 2)
  safe_notify(trace, "Execution Trace", vim.log.levels.WARN)
end

------------------------------------------------------------
-- Dump value safely
------------------------------------------------------------
function M.dump(value, opts)
  opts = opts or {}
  opts.loc = opts.loc or M.get_loc()

  if vim.in_fast_event() then
    return vim.schedule(function() M.dump(value, opts) end)
  end

  local msg = vim.inspect(value)
  local title = "Debug: " .. vim.fn.fnamemodify(opts.loc, ":~:.")

  safe_notify(msg, title)
end

------------------------------------------------------------
-- Safe size estimation (Protected Recursion)
------------------------------------------------------------
local function estimate_size(value, visited, depth)
  if value == nil or (depth or 0) > 50 then return 0 end -- Safety limit

  visited = visited or {}
  if visited[value] then return 0 end
  visited[value] = true

  local t = type(value)
  if t == "boolean" then return 4
  elseif t == "number" then return 8
  elseif t == "string" then return #value + 24
  elseif t == "function" then return 64
  elseif t == "table" then
    local size = 64
    for k, v in pairs(value) do
      size = size + estimate_size(k, visited, (depth or 0) + 1)
      size = size + estimate_size(v, visited, (depth or 0) + 1)
    end
    return size
  end
  return 0
end

------------------------------------------------------------
-- Loaded module memory inspection (Hacker Style)
------------------------------------------------------------
function M.module_leaks(filter)
  local sizes = {}
  for name, mod in pairs(package.loaded) do
    if not filter or name:match(filter) then
      local root = name:match("^([^%.]+)") or name
      sizes[root] = sizes[root] or { module = root, raw_size = 0 }
      sizes[root].raw_size = sizes[root].raw_size + estimate_size(mod)
    end
  end

  local list = vim.tbl_values(sizes)
  table.sort(list, function(a, b) return a.raw_size > b.raw_size end)

  -- Add readable size before dumping
  for _, item in ipairs(list) do
    item.size = format_bytes(item.raw_size)
    item.raw_size = nil -- Cleanup for cleaner dump
  end

  M.dump(list, { loc = "module_leaks" })
end

return M
