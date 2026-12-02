-- Run with: rex do ~/.config/rex/watch-pane-titles.lua --all
local titles = require("pane-titles")
local pending = {}

-- Coalesce bursts of layout events. Our own label writes emit view changes too;
-- the formatter compares labels before writing, so those settle without a loop.
local function schedule(ctx)
  local id = ctx.session_id
  if not id or pending[id] then return end
  pending[id] = rex.after(0.1, function()
    pending[id] = nil
    local ok, err = pcall(titles.refresh, id)
    if not ok then io.stderr:write(tostring(err) .. "\n") end
  end)
end

rex.on("session_created", schedule)
rex.on("session_destroyed", function(ctx, ev)
  local id = ctx.session_id or ev.session_id
  if pending[id] then
    pending[id]:cancel()
    pending[id] = nil
  end
end)
rex.on("session_view_changed", schedule)
rex.on("terminal.title_changed", schedule)

-- Also reconcile periodically in case an event was missed during reconnect.
rex.every(10, titles.refresh_all)
titles.refresh_all()
