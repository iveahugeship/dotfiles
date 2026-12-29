-- Panes -----------------------------------------------------------
rex.bind("cmd+h", "pane.focus", { direction = "left" })
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+k", "pane.focus", { direction = "up" })
rex.bind("cmd+l", "pane.focus", { direction = "right" })

rex.bind("cmd+shift+h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("cmd+shift+j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("cmd+shift+k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("cmd+shift+l", "pane.resize", { direction = "right", amount = 5 })

rex.bind("cmd+ctrl+h", "pane.split", { direction = "down" })
rex.bind("cmd+ctrl+v", "pane.split", { direction = "right" })

rex.bind("cmd+w", "pane.close")
rex.bind("cmd+x", "pane.close_others")

rex.bind("cmd+f", "pane.zoom")

-- Tabs ------------------------------------------------------------
rex.bind("cmd+t", "client.tab.new")

rex.bind("cmd+shift+w", "client.tab.close")
rex.bind("cmd+shift+x", "client.tab.close_others")

-- Sessions --------------------------------------------------------
rex.bind("cmd+n", "session.new")

rex.bind("cmd+ctrl+w", "session.close")
rex.bind("cmd+ctrl+t", "session.undo_close")

rex.bind("cmd+s", "session.switch")

-- Client  ---------------------------------------------------------
rex.bind("cmd+p", "client.palette.toggle")
rex.bind("cmd+o", "client.sidebar.activity.toggle")

-- Terminal passthrough --------------------------------------------
-- Cmd+<key> can't be encoded for a TUI, so an unbound cmd+d reaches the
-- terminal as nothing. Send Alt+D (ESC d) instead, which is what sofka's
-- `delete = "alt-d"` listens for (same mapping as ghostty's cmd+d).
rex.bind("cmd+d", "pane.send_key", { key = "alt+d" })

-- Actions ---------------------------------------------------------
rex.bind("ctrl+/", "search")
rex.bind("ctrl+k", "sofka")
rex.bind("ctrl+y", "hints_url")
