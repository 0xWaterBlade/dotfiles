-- discipline.lua
-- Optimized Motion Discipline for Eng. Joe
-- Encourages efficient movement (Jumps, Search, Paragraphs)

local M = {}

local MAX_REPEAT = 10
local RESET_TIME = 1500
local ENABLED = true

local counters = {}
local timers = {}

local function notify(msg)
  pcall(vim.notify, msg, vim.log.levels.WARN, {
    title = "Motion Discipline",
    timeout = 1000,
    render = "wrapped-compact",
  })
end

local function reset_key(key)
  counters[key] = 0
  if timers[key] then
    timers[key]:stop()
    -- We don't close here to reuse the timer handle if possible
  end
end

function M.cowboy()
  if not ENABLED then return end

  -- Expanded key list to include word motions
  for _, key in ipairs({ "h", "j", "k", "l", "w", "b", "e" }) do
    counters[key] = 0

    vim.keymap.set("n", key, function()
      -- Ignore if:
      -- 1. Count is provided (e.g., 10j)
      -- 2. Buffer is special (Telescope, Terminal, Oil)
      if vim.v.count > 0 or vim.bo.buftype ~= "" then
        reset_key(key)
        return key
      end

      counters[key] = (counters[key] or 0) + 1

      if counters[key] >= MAX_REPEAT then
        notify("Hold it! Use Jumps (<C-d>), Search (/), or Paragraphs ({/})")
        reset_key(key)
        return "" -- Blocking the move! This is true discipline.
      end

      -- Reset timer logic
      if timers[key] then
        timers[key]:stop()
      else
        timers[key] = vim.uv.new_timer()
      end

      timers[key]:start(RESET_TIME, 0, vim.schedule_wrap(function()
        counters[key] = 0
      end))

      return key
    end, { expr = true, silent = true })
  end
end

function M.toggle()
  ENABLED = not ENABLED
  notify(ENABLED and "Discipline ACTIVE 🤠" or "Discipline DISABLED ️🕊️")
end

return M
