-- sofka: open `sofka` in its own session, reusing it if it already exists.

-- Constants ------------------------------------------------------------

local shell = "com.superlogical.terminal.shell"

-- Helpers --------------------------------------------------------------

-- Returns the id of the session labelled `label`, or nil.
local function find_session(label)
  local res, err = rex.call("session.list")
  if err ~= nil then error(err, 0) end
  for _, s in ipairs(res.sessions or {}) do
    if s.label == label then return s.session_id end
  end
end

-- Action ---------------------------------------------------------------

-- Selects the sofka session, creating it first if needed.
rex.action{
  name  = "sofka",
  title = "Sofka: open in separate session",
  run   = function(ctx, args)
    local id = find_session("sofka")
    if id == nil then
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
