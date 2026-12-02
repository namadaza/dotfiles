-- Shared pane-label formatter for the manual action and background watcher.
local M = {}

function M.refresh(session_id)
  local attached, view_err = rex.call("session.attach", { session_id = session_id })
  if view_err then error(view_err, 0) end
  local view = attached.view
  for index, window in ipairs(view.windows or {}) do
    local tab_name = window.label or ""
    -- Default server window labels are IDs, not useful tab names.
    if tab_name == "" or tab_name:match("^Window %x+$") then
      local terminal = rex.block.call("com.superlogical.terminal", "title", {
        session_id = session_id,
        block_id = window.focused_block_id,
      })
      tab_name = terminal and terminal.title or "Terminal"
      if tab_name == "" then tab_name = "Terminal" end
    end
    local title = (view.label or "Session") .. " · " .. index .. " · " .. tab_name
    title = title:gsub("%c", " ")
    -- Limit by UTF-8 characters without splitting a multibyte character.
    local chars = {}
    for char in title:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
      if #chars == 128 then break end
      chars[#chars + 1] = char
    end
    title = table.concat(chars)
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.creator_name == "com.superlogical.terminal" and block.label ~= title then
          local _, label_err = rex.session.set_block_label{
            session_id = session_id,
            block_id = block.block_id,
            label = title,
          }
          if label_err then error(label_err, 0) end
        end
      end
    end
  end
end

function M.refresh_all()
  local result, err = rex.call("session.list", {})
  if err then error(err, 0) end
  for _, session in ipairs(result.sessions or {}) do
    M.refresh(session.session_id)
  end
end

return M
