-- Numbered navigation is explicitly scoped to the invoking session.
rex.action{
  name = "session_tab_goto",
  title = "Go to Tab in Current Session",
  args = { index = "integer" },
  run = function(ctx, args)
    if not ctx.session_id then error("No current session", 0) end
    local view, err = rex.session.view{ session_id = ctx.session_id }
    if err then error(err, 0) end
    local window = view.windows[args.index]
    if not window then return end
    rex.client.queue("session.select", {
      session_id = ctx.session_id,
      window_id = window.window_id,
    })
    return { session_id = ctx.session_id, window_id = window.window_id }
  end,
}

-- tmux bindings (prefix: ctrl+b)
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })
rex.bind("alt+h", "client.tab.previous")
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "client.tab.next")
rex.bind("alt+enter", "client.tab.new")
rex.bind("alt+,", "client.tab.rename")
-- Select a tab within the current session.
rex.bind("ctrl+b>1", "session_tab_goto", { index = 1 })
rex.bind("ctrl+b>2", "session_tab_goto", { index = 2 })
rex.bind("ctrl+b>3", "session_tab_goto", { index = 3 })
rex.bind("ctrl+b>4", "session_tab_goto", { index = 4 })
rex.bind("ctrl+b>5", "client.tab.new")
rex.bind("alt+1", "session_tab_goto", { index = 1 })
rex.bind("alt+2", "session_tab_goto", { index = 2 })
rex.bind("alt+3", "session_tab_goto", { index = 3 })
rex.bind("alt+4", "session_tab_goto", { index = 4 })
-- Leave alt+backspace available for deleting the previous word in the shell.
rex.bind("ctrl+b>s", "session.switch")

-- Send the prefix itself to terminal programs.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- kitty bindings
rex.bind("shift+cmd+i", "client.tab.rename")
