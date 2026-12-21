-- Custom actions

local shell = "com.superlogical.terminal.shell"

-- Find a session by its label. Returns the session id or nil.
local function find_session(label)
  local res, err = rex.call("session.list")
  if err ~= nil then error(err, 0) end
  for _, s in ipairs(res.sessions or {}) do
    if s.label == label then return s.session_id end
  end
end

rex.action{
  name  = "sofka",
  title = "Sofka: open in separate session",
  run   = function(ctx, args)
    local id = find_session("sofka")
    if id == nil then
      -- sofka is a zsh alias (see .zshrc), so it needs an interactive shell.
      -- The session closes when sofka exits.
      local created, err = rex.call("session.create", {
        label = "sofka",
        initial_windows = {
          {
            window_label = "sofka",
            layout = rex.layout.block{
              flavor  = shell,
              options = { command = { "zsh", "-ic", "sofka" } },
            },
          },
        },
      })
      if err ~= nil then error(err, 0) end
      id = created.session_id
    end
    rex.client.queue("session.select", { session_id = id })
  end,
}
