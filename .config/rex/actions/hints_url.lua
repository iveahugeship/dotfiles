-- hints_url: pick a URL visible on screen, open it and focus the browser.

-- Constants ------------------------------------------------------------

local terminal = "com.superlogical.terminal"

local URL_PATTERN   = "https?://[^%s<>\"'`]+"
local TRAILING_JUNK = "[%.,;:!%?%)%]}>]+$"
local FOCUS_DELAY   = 0.5 -- s; Rex grabs focus back when the palette closes

-- Shell scripts per OS that raise the app handling a URL ($1). Best effort.
local FOCUS_SCRIPTS = {
  -- Also switches Spaces when Rex is fullscreen.
  Darwin = [[
sleep 0.5
osascript -l JavaScript -e 'function run(a){
  ObjC.import("AppKit");
  var p = $.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL($.NSURL.URLWithString(a[0]));
  if (p) Application(ObjC.unwrap(p.path)).activate()
}' "$1"]],

  -- X11 only (wmctrl or xdotool); Wayland doesn't allow focusing other windows.
  Linux = [[
sleep 0.5
d=$(xdg-mime query default "x-scheme-handler/${1%%:*}" 2>/dev/null)
c=${d%.desktop}; c=${c##*.}
[ -n "$c" ] || exit 0
if command -v wmctrl >/dev/null 2>&1; then wmctrl -x -a "$c"
elif command -v xdotool >/dev/null 2>&1; then
  w=$(xdotool search --onlyvisible --class "$c" | head -n 1)
  [ -n "$w" ] && xdotool windowactivate "$w"
fi]],
}

-- Helpers --------------------------------------------------------------

-- Returns the URLs on the visible screen, deduplicated, bottom first.
local function visible_urls()
  local res, err = rex.block.call(terminal, "format", {
    area   = { from = { tag = "active", x = 0, y = 0 } },
    unwrap = true,
    trim   = true,
  })
  if err ~= nil then error(err, 0) end

  -- A server older than the `area` parameter ignores it and returns the whole
  -- scrollback. Unwrapped screen text never has more lines than the screen has
  -- rows, so more lines than that means the area was ignored.
  local size = rex.block.call(terminal, "size", {})
  local content = res.content or ""
  local _, newlines = content:gsub("\n", "")
  if size ~= nil and size.rows ~= nil and newlines + 1 > size.rows then
    error("Rex server ignores `area` and returned the whole scrollback; restart it (rex server stop)", 0)
  end

  local seen, urls = {}, {}
  for url in content:gmatch(URL_PATTERN) do
    url = url:gsub(TRAILING_JUNK, "")
    if not seen[url] then
      seen[url] = true
      table.insert(urls, 1, url)
    end
  end
  return urls
end

-- Returns the OS name from `uname -s`, or "" if unknown.
local function os_name()
  local r = rex.exec({ "uname", "-s" })
  return (r ~= nil and r.ok) and r.stdout:gsub("%s+$", "") or ""
end

-- Raises the app that handles `url`, if we know how on this OS.
local function focus_handler(url)
  local script = FOCUS_SCRIPTS[os_name()]
  if script == nil then return end
  local body = script:gsub("sleep 0%.5", "sleep " .. FOCUS_DELAY, 1)
  rex.exec.start({ "sh", "-c", body, "sh", url }, { detach = true })
end

-- Action ---------------------------------------------------------------

-- Lists the URLs on screen, opens the chosen one and focuses its app.
rex.action{
  name  = "hints_url",
  title = "Hints: open URL from screen",
  run   = function(ctx, args)
    local urls = visible_urls()
    if #urls == 0 then return end

    local items = {}
    for _, url in ipairs(urls) do
      items[#items + 1] = { id = url, title = url, icon = "link" }
    end

    local url = rex.ui.pick{
      title       = "Open URL",
      placeholder = "Filter links",
      items       = items,
    }
    if url == nil then return end

    rex.client.queue("client.url.open", { url = url })
    focus_handler(url)
  end,
}
