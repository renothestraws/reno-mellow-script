-- @noindex
-- Shared code of the "Display" scripts: a small bubble showing the active tool.
-- Loaded by the two Display scripts, which set:
--   TB_ROOT   = folder holding TB_lib.lua
--   TB_WIN_CTX = "main" (arrange) or "midi" (MIDI editor)

local dir = TB_ROOT
dofile(dir .. "TB_lib.lua")

if not reaper.ImGui_GetBuiltinPath then
  reaper.MB("This script needs ReaImGui.\nInstall it with ReaPack (ReaTeam Extensions), then restart REAPER.",
    "Tool Buddy", 0)
  return
end
package.path = reaper.ImGui_GetBuiltinPath() .. "/?.lua"
local ImGui = require "imgui" "0.9"

-- toolbar toggle on while open; launching it again closes it
if reaper.set_action_options then reaper.set_action_options(1 | 2 | 4) end
local _, _, self_sec, self_cmd = reaper.get_action_context()
local function set_self_toggle(on)
  if self_cmd and self_cmd > 0 then
    reaper.SetToggleCommandState(self_sec, self_cmd, on and 1 or 0)
    reaper.RefreshToolbar2(self_sec, self_cmd)
  end
end
set_self_toggle(true)

TB.set_context(TB_WIN_CTX or "main")
TB.ensure_init()
local CTX = TB.context
if self_sec == TB.section then TB.register_self("cmd_display") end

-- Open / close handshake. The running window writes a heartbeat (not saved) every frame.
-- A launch that finds a fresh heartbeat is a "close" request: it tells the running
-- window to close and stops. "disp_wanted" (saved) remembers whether the window is open,
-- so TB_startup.lua can reopen it when REAPER starts.
local S = "ReNoMellow_ToolBuddy"
local HB, QUIT = "disp_hb_" .. CTX, "disp_quit_" .. CTX
local hb = tonumber(reaper.GetExtState(S, HB))
if hb and reaper.time_precise() - hb < 1.0 then
  reaper.SetExtState(S, QUIT, "1", false)
  TB.csets("disp_wanted", "0")
  if reaper.set_action_options then reaper.set_action_options(8) end
  set_self_toggle(false)
  return
end
reaper.DeleteExtState(S, QUIT, false)
TB.csets("disp_wanted", "1")

-- Adds (once) a small block to Scripts/__startup.lua that reopens the Display windows
-- when REAPER starts. The block only runs TB_startup.lua if it still exists.
local function ensure_startup_hook()
  local sp = reaper.GetResourcePath() .. "/Scripts/__startup.lua"
  local target = dir .. "TB_startup.lua"
  local block = "-- >>> ReNo Mellow Tool Buddy (reopens the Display windows)\n"
    .. "do local f = [[" .. target .. "]]; if reaper.file_exists(f) then dofile(f) end end\n"
    .. "-- <<< ReNo Mellow Tool Buddy\n"
  local cur = ""
  local fh = io.open(sp, "r")
  if fh then cur = fh:read("a") or ""; fh:close() end
  local orig = cur
  -- remove the block written by the former "Swiss Army Knife" version
  cur = cur:gsub("%-%- >>> ReNo Mellow Swiss Army Knife.-%-%- <<< ReNo Mellow Swiss Army Knife\n?", "")
  if not cur:find(block, 1, true) then
    local a, b = cur:find("%-%- >>> ReNo Mellow Tool Buddy.-%-%- <<< ReNo Mellow Tool Buddy\n?")
    if a then
      cur = cur:sub(1, a - 1) .. block .. cur:sub(b + 1)
    else
      if cur ~= "" and not cur:match("\n$") then cur = cur .. "\n" end
      cur = cur .. block
    end
  end
  if cur == orig then return end
  fh = io.open(sp, "w")
  if fh then fh:write(cur); fh:close() end
end
ensure_startup_hook()

local function opt(k, default) return TB.setting("disp_" .. k .. "_" .. CTX, default) end
local function set_opt(k, v) TB.set_setting("disp_" .. k .. "_" .. CTX, v) end

local FONT_MIN, FONT_MAX = 10, 28
local COL_BG     = 0x2B2D31FF
local COL_NAME   = 0x7CF0A6FF
local COL_SEP    = 0x55585EFF
local COL_LABEL  = 0x9A9A9AFF

local ctx
local fonts = {}
local icon = nil
local close_request = false
local first_frame = true
-- docking (opt-in, right-click / menu "Dock in REAPER docker"): the dock id is kept
-- between launches (negative = REAPER docker, 0 = floating)
local DOCK_SEC, DOCK_KEY = "ReNo_Buddy_Dock", (CTX == "midi") and "ToolBuddy_MIDI" or "ToolBuddy"
local function dock_saved() return tonumber(reaper.GetExtState(DOCK_SEC, DOCK_KEY)) or 0 end
local dock_next, is_docked = nil, false
-- dock state: read again only when the mouse is released (no flicker while dragging);
-- a docked -> floating change is saved after 2 s only, because when REAPER closes the
-- dockers go away before the script stops and the docker would otherwise be forgotten
local saved_dock, undock_since = nil, nil
local function dock_save(v) v = tostring(v); saved_dock = v; reaper.SetExtState(DOCK_SEC, DOCK_KEY, v, true) end
local function dock_track()
  if ImGui.IsMouseDown(ctx, ImGui.MouseButton_Left) then return end
  local d = ImGui.IsWindowDocked(ctx)
  if d then
    undock_since = nil
    is_docked = true
    local id = tostring(ImGui.GetWindowDockID(ctx))
    if id ~= saved_dock and id ~= "0" then dock_save(id) end
  else
    is_docked = false
    if saved_dock ~= "0" then
      undock_since = undock_since or reaper.time_precise()
      if reaper.time_precise() - undock_since > 2 then dock_save("0"); undock_since = nil end
    end
  end
end
saved_dock = reaper.GetExtState(DOCK_SEC, DOCK_KEY)
local function dock_menu_item()
  if ImGui.MenuItem(ctx, "Dock in REAPER docker", nil, is_docked) then
    dock_next = is_docked and 0 or -1
    if dock_next == 0 then dock_save("0") end
  end
end

local function text_size()
  return math.max(FONT_MIN, math.min(FONT_MAX, math.floor(opt("font", 16))))
end

local function open_toolbox()
  local id = TB.cgets("cmd_toolbox")
  local cmd = TB.resolve(id)
  if cmd == 0 then
    reaper.MB("Open the Toolbox once from the Action List first.", "Tool Buddy", 0)
    return
  end
  if CTX == "midi" then
    if reaper.MIDIEditor_GetActive() then reaper.MIDIEditor_LastFocused_OnCommand(cmd, false)
    else reaper.MB("Open a MIDI editor first.", "Tool Buddy", 0) end
  else
    reaper.Main_OnCommand(cmd, 0)
  end
end

local function step(dir_)
  local cur, n = TB.get_current(), TB.NSLOTS
  for k = 1, n do
    local i = ((cur - 1 + dir_ * k) % n) + 1
    if not TB.is_empty(i) then TB.set_current(i) return end
  end
end

local function draw_menu()
  if ImGui.BeginPopupContextWindow(ctx) then
    if ImGui.MenuItem(ctx, "Open Toolbox") then open_toolbox() end
    if ImGui.MenuItem(ctx, "Next tool") then step(1) end
    if ImGui.MenuItem(ctx, "Previous tool") then step(-1) end
    ImGui.Separator(ctx)
    ImGui.SetNextItemWidth(ctx, 140)
    local ch, v = ImGui.SliderInt(ctx, "Text size", text_size(), FONT_MIN, FONT_MAX)
    if ch then set_opt("font", v) end
    ImGui.Separator(ctx)
    dock_menu_item()
    if ImGui.MenuItem(ctx, "Close") then
      TB.csets("disp_wanted", "0")
      close_request = true
    end
    ImGui.EndPopup(ctx)
  end
end

local editor_since = nil

-- (re)creates the ImGui context with its fonts and icon
local function create_context()
  ctx = ImGui.CreateContext((CTX == "midi") and "ReNo Mellow - Tool Buddy MIDI Display" or "ReNo Mellow - Tool Buddy Display")
  first_frame, is_docked = true, false
  fonts = {}
  for sz = FONT_MIN, FONT_MAX do
    fonts[sz] = ImGui.CreateFont("sans-serif", sz)
    ImGui.Attach(ctx, fonts[sz])
  end
  icon = nil
  local path = reaper.GetResourcePath() .. "/Data/toolbar_icons/ReNo_ToolBuddy.png"
  if reaper.file_exists(path) then
    local ok, img = pcall(ImGui.CreateImage, path)
    if ok and img then icon = img; ImGui.Attach(ctx, icon) end
  end
end

local function loop()
  reaper.SetExtState(S, HB, tostring(reaper.time_precise()), false)
  if reaper.GetExtState(S, QUIT) == "1" then
    reaper.DeleteExtState(S, QUIT, false)
    return -- closed by a new launch of the script
  end
  if close_request then return end

  -- MIDI version: while no MIDI editor is open, the ImGui context is dropped
  -- entirely (no hidden window left behind, which made REAPER crash when a
  -- window set was saved). It is created again, at the same saved place, once a
  -- MIDI editor has been open for a short moment.
  if CTX == "midi" then
    if not reaper.MIDIEditor_GetActive() then
      ctx = nil          -- unused this cycle: ReaImGui frees it
      editor_since = nil
      reaper.defer(loop)
      return
    end
    if not ctx then
      editor_since = editor_since or reaper.time_precise()
      if reaper.time_precise() - editor_since < 0.4 then reaper.defer(loop) return end
      create_context()
    end
  end

  local sz = text_size()
  ImGui.PushFont(ctx, fonts[sz])
  ImGui.PushStyleColor(ctx, ImGui.Col_WindowBg, COL_BG)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowRounding, 8)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 12, 6)

  if first_frame then dock_next = dock_saved(); first_frame = false end
  if dock_next then ImGui.SetNextWindowDockID(ctx, dock_next); dock_next = nil end

  local flags = ImGui.WindowFlags_NoTitleBar | ImGui.WindowFlags_NoScrollbar
    | ImGui.WindowFlags_NoScrollWithMouse | ImGui.WindowFlags_NoCollapse
  if not is_docked then flags = flags | ImGui.WindowFlags_AlwaysAutoResize end
  local title = (CTX == "midi") and "Tool Buddy MIDI - Active tool" or "Tool Buddy - Active tool"
  local visible, open = ImGui.Begin(ctx, title, true, flags)
  if visible then
    dock_track()
    local cur = TB.get_current()
    local name = TB.display_name(cur)
    local h = ImGui.GetTextLineHeight(ctx)

    -- Tool Buddy icon (first state of the toolbar icon), or a short label if it is missing
    if icon then
      ImGui.Image(ctx, icon, h * 1.4, h * 1.4, 0, 0, 1 / 3, 1)
      ImGui.SameLine(ctx)
      if CTX == "midi" then
        ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) + h * 0.2)
        ImGui.TextColored(ctx, COL_LABEL, "MIDI")
        ImGui.SameLine(ctx)
        ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) - h * 0.2)
      end
    else
      ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) + h * 0.2)
      ImGui.TextColored(ctx, COL_LABEL, (CTX == "midi") and "TB MIDI" or "TB")
      ImGui.SameLine(ctx)
      ImGui.SetCursorPosY(ctx, ImGui.GetCursorPosY(ctx) - h * 0.2)
    end

    -- separator
    local x, y = ImGui.GetCursorScreenPos(ctx)
    local dl = ImGui.GetWindowDrawList(ctx)
    ImGui.DrawList_AddLine(dl, x + 4, y, x + 4, y + h * 1.4, COL_SEP, 1.5)
    ImGui.Dummy(ctx, 10, h * 1.4)
    ImGui.SameLine(ctx)

    -- tool name, vertically centered
    local cy = ImGui.GetCursorPosY(ctx)
    ImGui.SetCursorPosY(ctx, cy + (h * 1.4 - h) / 2)
    ImGui.TextColored(ctx, COL_NAME, name)
    local name_hovered = ImGui.IsItemHovered(ctx)

    if ImGui.IsWindowHovered(ctx) then
      if ImGui.IsMouseDoubleClicked(ctx, ImGui.MouseButton_Left) then open_toolbox() end
      local wheel = ImGui.GetMouseWheel(ctx)
      if wheel and wheel ~= 0 then step(wheel > 0 and -1 or 1) end
      if name_hovered then
        -- over the tool name: what its three actions do
        local t = TB.get_tool(cur)
        local function desc(id)
          if id == "" then return "(none)" end
          return TB.action_name(id) or ("not found: " .. id)
        end
        ImGui.SetTooltip(ctx, string.format("%s\nMain:  %s\nAlt:   %s\nAlt 2: %s",
          name, desc(t.main), desc(t.alt), desc(t.alt2)))
      else
        ImGui.SetTooltip(ctx, "Double-click: open the Toolbox\nMouse wheel: previous / next tool\nRight-click: options\nDrag: move")
      end
    end

    draw_menu()
    ImGui.End(ctx)
  end

  ImGui.PopStyleVar(ctx, 2)
  ImGui.PopStyleColor(ctx)
  ImGui.PopFont(ctx)

  if close_request then open = false end
  if open then reaper.defer(loop) end
end

reaper.atexit(function()
  if reaper.set_action_options then reaper.set_action_options(8) end
  set_self_toggle(false)
end)

reaper.defer(function()
  if CTX ~= "midi" then create_context() end -- the MIDI version waits for a MIDI editor
  loop()
end)
