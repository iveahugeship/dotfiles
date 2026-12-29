-- sofka: toggle the `sofka` Kubernetes TUI in a floating overlay. Pressing the
-- key again closes it.

-- Constants ------------------------------------------------------------

local terminal = "com.superlogical.terminal"

-- Label of the pane, so a second press of the key finds a sofka that is still
-- starting, before it is the foreground process.
local LABEL = "sofka"

-- Helpers --------------------------------------------------------------

-- Returns `res`, raising `err` if the Rex call failed.
local function must(res, err)
  if err ~= nil then error(err, 0) end
  return res
end

-- Returns whether sofka is the foreground process of the block `id`.
local function runs_sofka(id)
  local p = must(rex.block.call(terminal, "process", { block_id = id }))
  return p.foreground ~= nil and p.foreground.name == "sofka"
end

-- Returns the ids of the open sofka blocks.
local function open_blocks()
  local ids = {}
  for _, b in ipairs(must(rex.session.list_blocks{}).blocks or {}) do
    if b.creator_name == terminal and (b.label == LABEL or runs_sofka(b.block_id)) then
      table.insert(ids, b.block_id)
    end
  end
  return ids
end

-- Action ---------------------------------------------------------------

-- Closes the open sofka blocks, or opens a new overlay if there are none. The
-- interactive shell gives sofka the alias from .zshrc.
rex.action{
  name  = "sofka",
  title = "Sofka: toggle overlay",
  run   = function(ctx, args)
    local open = open_blocks()
    if #open == 0 then
      return must(rex.session.new_layer{
        bounds = { 0.04, 0.04, 0.92, 0.92 },
        focus  = true,
        layout = rex.layout.block{
          flavor  = terminal .. ".shell",
          label   = LABEL,
          options = { command = { "zsh", "-ic", "sofka" } },
        },
      })
    end

    for _, id in ipairs(open) do
      must(rex.call("block.close", { session_id = ctx.session_id, block_id = id }))
    end
    return { closed = open }
  end,
}
