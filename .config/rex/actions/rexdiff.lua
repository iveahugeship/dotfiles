-- rexdiff: toggle the rexdiff review pane beside the agent, so its changes can
-- be reviewed and comments sent back. Pressing the key again closes it.

-- Constants ------------------------------------------------------------

local BIN      = "/opt/homebrew/bin/rexdiff"
local terminal = "com.superlogical.terminal"

local PLACEMENT = "overlay" -- split, zoomed, tab or overlay
local DIRECTION = "right" -- of the split: right or down

local PLACEMENTS = { split = true, zoomed = true, tab = true, overlay = true }
local DIRECTIONS = { right = "horizontal", down = "vertical" }

-- A new pane has this label until rexdiff runs and gives it another one, so a
-- second press of the key finds a rexdiff that is still starting.
local STARTING = "starting rexdiff"

-- Passed to `rexdiff --config` as JSON. Uncomment a line to override it.
local CONFIG = {
  -- layout           = "unified", -- or split
  -- diff_editor      = "vimdiff {old} {new}", -- for E, if the editor has no diff mode
  -- editor_placement = "right", -- where e opens a terminal editor: right, down or float
}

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

-- Rex keeps the program status after its program stops, so the block counts
-- only while the process that reported the status is in the foreground.
local function runs_rexdiff(id)
  for _, r in ipairs(call("program_status", id).records or {}) do
    if r.app == "rexdiff" and r.owner then
      local fg = call("process", id).foreground
      return fg ~= nil and fg.pid == r.owner.pid
    end
  end
  return false
end

-- Returns the rexdiff blocks the key closes: those in the window of `block_id`
-- and those alone in a window, as the `tab` placement opens them. A rexdiff
-- beside an agent in another window stays.
local function reviewers(block_id)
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
      and (b.label == STARTING or runs_rexdiff(b.block_id)) then
      table.insert(ids, b.block_id)
    end
  end
  return ids
end

-- Fails early on a bad config: if rexdiff stopped at once in a new pane, the
-- pane would close and the error would never be seen.
local function check(config)
  local r, err = rex.exec({ BIN, "--check", "--config", config })
  if r == nil then error(err, 0) end
  if not r.ok then error((r.stderr:gsub("%s+$", "")), 0) end
end

-- Opens rexdiff for the agent in `ctx.block_id`, in its cwd. The shell flavor
-- gives rexdiff the login environment, such as EDITOR.
local function open_rexdiff(ctx, placement, config)
  local p = call("process", ctx.block_id)
  local cwd = (p.foreground or {}).cwd or (p.child or {}).cwd
  local node = rex.layout.block{
    flavor  = terminal .. ".shell",
    label   = STARTING,
    options = {
      command = { BIN, "--agent", ctx.block_id, "--config", config },
      cwd     = cwd,
    },
  }

  if placement == "tab" then
    return must(rex.session.new_window{ window_label = "rexdiff", layout = node })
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
    ratio     = 0.45,
    focus     = true,
    layout    = node,
  })
  if placement == "zoomed" then
    must(rex.session.zoom_block{ block_id = s.block_ids[1], zoom = true })
  end
  return s
end

-- Action ---------------------------------------------------------------

-- Closes the open rexdiff blocks, or opens a new one if there are none.
rex.action{
  name        = "rexdiff",
  title       = "Rexdiff: toggle review beside agent",
  description = "Review the agent's changes beside it and send comments back",
  category    = "rexdiff",
  keywords    = "diff review git comments agent",
  args        = { placement = "string?" },
  run         = function(ctx, args)
    local placement = args.placement or PLACEMENT
    if not PLACEMENTS[placement] then
      error("unknown placement " .. tostring(placement)
        .. "; use split, zoomed, tab, or overlay", 0)
    end

    local open = reviewers(ctx.block_id)
    if #open == 0 then
      local config, err = rex.json.encode(CONFIG)
      if config == nil then error("config: " .. err, 0) end
      check(config)
      return open_rexdiff(ctx, placement, config)
    end

    for _, id in ipairs(open) do
      must(rex.call("block.close", { session_id = ctx.session_id, block_id = id }))
    end
    return { closed = open }
  end,
}
