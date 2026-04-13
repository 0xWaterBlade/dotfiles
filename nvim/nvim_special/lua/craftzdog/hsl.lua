-- hsl.lua
-- Optimized Color Utilities for Eng. Joe
-- Supports Hex, RGB, HSL with precise rounding and safe buffer manipulation

local M = {}

------------------------------------------------------------
-- 1. Helper: Math Rounding & Clamping
------------------------------------------------------------
local function round(v)
  return math.floor(v + 0.5)
end

local function clamp(v, min, max)
  return math.max(min, math.min(max, v))
end

------------------------------------------------------------
-- 2. Conversions (Core Engine)
------------------------------------------------------------
function M.hex_to_rgb(hex)
  hex = hex:lower():gsub("#", "")
  if #hex == 3 then
    hex = hex:gsub(".", "%0%0")
  end
  if #hex ~= 6 then return nil end

  local r = tonumber(hex:sub(1, 2), 16)
  local g = tonumber(hex:sub(3, 4), 16)
  local b = tonumber(hex:sub(5, 6), 16)

  return r / 255, g / 255, b / 255
end

function M.rgb_to_hsl(r, g, b)
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local h, s, l = 0, 0, (max + min) / 2

  if max ~= min then
    local d = max - min
    s = l > 0.5 and d / (2 - max - min) or d / (max + min)
    if max == r then h = (g - b) / d + (g < b and 6 or 0)
    elseif max == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    h = h / 6
  end
  return h * 360, s * 100, l * 100
end

-- New: Convert HSL back to Hex for quick CSS patching
function M.hsl_to_hex(h, s, l)
  local r, g, b = M.hsl_to_rgb(h, s, l)
  return string.format("#%02x%02x%02x", round(r * 255), round(g * 255), round(b * 255))
end

------------------------------------------------------------
-- 3. String Formatters
------------------------------------------------------------
function M.hex_to_hsl_string(hex)
  local r, g, b = M.hex_to_rgb(hex)
  if not r then return nil end
  local h, s, l = M.rgb_to_hsl(r, g, b)
  return string.format("hsl(%d, %d%%, %d%%)", round(h), round(s), round(l))
end

------------------------------------------------------------
-- 4. Buffer Manipulation (The Smart Part)
------------------------------------------------------------
function M.replace_hex_with_hsl()
  local mode = vim.api.nvim_get_mode().mode
  local start_line, end_line

  if mode:match("[vV]") then
    -- Force exit visual mode to update marks
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "x", true)
    start_line = vim.api.nvim_buf_get_mark(0, "<")[1] - 1
    end_line = vim.api.nvim_buf_get_mark(0, ">")[1]
  else
    local line = vim.api.nvim_win_get_cursor(0)[1]
    start_line, end_line = line - 1, line
  end

  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, start_line, end_line, false)

  for i, line in ipairs(lines) do
    -- Precision Regex: Matches 6-digits then 3-digits hex
    lines[i] = line:gsub("#%x%x%x%x%x%x", function(hex)
      return M.hex_to_hsl_string(hex) or hex
    end):gsub("#%x%x%x", function(hex)
      return M.hex_to_hsl_string(hex) or hex
    end)
  end

  vim.api.nvim_buf_set_lines(buf, start_line, end_line, false, lines)
end

return M
