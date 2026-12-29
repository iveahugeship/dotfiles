-- zoetrope: toggle the `zoe` flow graph of the agent's session. It follows the
-- live session of the agent's project, so no session id is needed. Pressing the
-- key again closes it.

-- Constants ------------------------------------------------------------

local BIN      = "/opt/homebrew/bin/zoe"
local terminal = "com.superlogical.terminal"

local PLACEMENT = "overlay" -- split, zoomed, tab or overlay
local DIRECTION = "right"   -- of the split: right or down

local PLACEMENTS = { split = true, zoomed = true, tab = true, overlay = true }
local DIRECTIONS = { right = "horizontal", down = "vertical" }

-- Label of the pane, so a second press of the key finds a zoe that is still
-- starting, before it is the foreground process.
local LABEL = "zoetrope"

-- Helpers --------------------------------------------------------------

-- Returns `res`, raising `err` if the Rex call failed.
local function must(res, err)
  if err ~= nil then error(err, 0) end
  return res
end

-- Calls a terminal `method` on the block `id`.
local function call(method, id)
  return must(rex.block.call(terminal, method, { block_id = id }))
end

-- Returns whether zoe is the foreground process of the block `id`.
local function runs_zoe(id)
  local fg = call("process", id).foreground
  return fg ~= nil and fg.name == "zoe"
end

-- Returns the zoe blocks the key closes: those in the window of `block_id` and
-- those alone in a window, as the `tab` placement opens them. A zoe beside an
-- agent in another window stays.
local function viewers(block_id)
  local blocks = must(rex.session.list_blocks{}).blocks or {}
  local here, count = nil, {}
  for _, b in ipairs(blocks) do
    local window = b.window_id or "" -- a detached block has none
    count[window] = (count[window] or 0) + 1
    if b.block_id == block_id then here = window end
  end

  local ids = {}
  for _, b in ipairs(blocks) do
    local window = b.window_id or ""
    if b.creator_name == terminal and (window == here or count[window] == 1)
      and (b.label == LABEL or runs_zoe(b.block_id)) then
      table.insert(ids, b.block_id)
    end
  end
  return ids
end

-- Opens zoe for the agent in `ctx.block_id`, on the sessions of its cwd. The
-- shell flavor gives zoe the login environment.
local function open_zoe(ctx, placement)
  local p = call("process", ctx.block_id)
  local cwd = (p.foreground or {}).cwd or (p.child or {}).cwd
  local command = { BIN }
  if cwd ~= nil then table.insert(command, cwd) end

  local node = rex.layout.block{
    flavor  = terminal .. ".shell",
    label   = LABEL,
    options = { command = command, cwd = cwd },
  }

  if placement == "tab" then
    return must(rex.session.new_window{ window_label = LABEL, layout = node })
  elseif placement == "overlay" then
    return must(rex.session.new_layer{
      bounds = { 0.04, 0.04, 0.92, 0.92 },
      layout = node,
      focus  = true,
    })
  end

  local s = must(rex.session.new_split{
    anchor_id = ctx.block_id,
    direction = DIRECTIONS[DIRECTION],
    side      = "after",
    ratio     = 0.5,
    focus     = true,
    layout    = node,
  })
  if placement == "zoomed" then
    must(rex.session.zoom_block{ block_id = s.block_ids[1], zoom = true })
  end
  return s
end

-- Action ---------------------------------------------------------------

-- Closes the open zoe blocks, or opens a new one if there are none.
rex.action{
  name        = "zoetrope",
  title       = "Zoetrope: toggle session graph of agent",
  description = "Watch the agent's session as a live flow graph",
  category    = "zoetrope",
  keywords    = "zoe zoetrope graph flow session agent subagents",
  args        = { placement = "string?" },
  run         = function(ctx, args)
    local placement = args.placement or PLACEMENT
    if not PLACEMENTS[placement] then
      error("unknown placement " .. tostring(placement)
        .. "; use split, zoomed, tab, or overlay", 0)
    end

    local open = viewers(ctx.block_id)
    if #open == 0 then
      return open_zoe(ctx, placement)
    end

    for _, id in ipairs(open) do
      must(rex.call("block.close", { session_id = ctx.session_id, block_id = id }))
    end
    return { closed = open }
  end,
}
