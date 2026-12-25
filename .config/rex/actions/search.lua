-- search: enter copy mode and start a backward search in the scrollback.
-- Inside copy mode: n = next match (further up), N = opposite direction.

-- Action ---------------------------------------------------------------

rex.action{
  name  = "search",
  title = "Search: scrollback in copy mode",
  run   = function(ctx, args)
    rex.client.queue("pane.copy_mode.enter")
    rex.client.queue("pane.copy_mode.search", { direction = "backward" })
  end,
}
