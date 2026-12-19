-- Rex configuration. Migrated from tmux (prefix ctrl+a).
-- Herdr and Ghostty had no key bindings to migrate.

-- The prefix starts a sequence. Press it twice to send it to the program.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Tabs
rex.bind("ctrl+a>ctrl+c", "client.tab.new")
rex.bind("ctrl+a>shift+h", "client.tab.previous")
rex.bind("ctrl+a>shift+l", "client.tab.next")
rex.bind("ctrl+a>r", "client.tab.rename")

-- Panes
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "down" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>c", "pane.close")
rex.bind("ctrl+a>x", "pane.move", { direction = "down" })

-- Sessions and configuration
rex.bind("ctrl+a>shift+'", "session.switch")
rex.bind("ctrl+a>shift+s", "session.switch")
rex.bind("ctrl+a>shift+r", "client.config.reload")

-- Resize
rex.bind("ctrl+a>,", "pane.resize", { amount = 20, direction = "left" })
rex.bind("ctrl+a>.", "pane.resize", { amount = 20, direction = "right" })
rex.bind("ctrl+a>-", "pane.resize", { amount = 7, direction = "down" })
rex.bind("ctrl+a>=", "pane.resize", { amount = 7, direction = "up" })

-- Repeat mode. It replaces the tmux "bind -r" repeat timer.
-- Press the prefix, then ctrl+r. Press enter or escape to go out of the mode.
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+a>ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/,", "pane.resize", { amount = 20, direction = "left" })
rex.bind("repeat/.", "pane.resize", { amount = 20, direction = "right" })
rex.bind("repeat/-", "pane.resize", { amount = 7, direction = "down" })
rex.bind("repeat/=", "pane.resize", { amount = 7, direction = "up" })
