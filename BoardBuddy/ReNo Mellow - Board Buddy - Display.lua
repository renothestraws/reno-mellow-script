-- @noindex
-- ReNo Mellow - Board Buddy : Display (small floating window, place it anywhere).
-- Shows the board followed (track or global, page), the last control moved and, in Full view,
-- 24 mini indicators. While the Display is open the Knob / Switch actions work, even with the
-- Board Buddy window closed.
-- Click on A / B: page | Click on TRK / GLB: track or global board
-- Click on a mini knob / LED: selects it (the wheel adjusts it; on a switch the wheel presses it)
-- Double-click on a LED: presses the switch | Double-click elsewhere: Board Buddy window
-- The meters of the board are shown under the indicators (option "Meters in the Display").
-- Right-click: menu
-- Launching the action again closes the Display.
local r = reaper
local dir = ({ r.get_action_context() })[2]:match("^(.*[/\\])")
dofile(dir .. "BB_lib.lua")
dofile(dir .. "BB_draw.lua")
dofile(dir .. "BB_meters.lua")

if not r.ImGui_GetBuiltinPath then
  r.MB("This script needs ReaImGui.\nInstall it with ReaPack (ReaTeam Extensions), then restart REAPER.",
    "Board Buddy", 0)
  return
end
package.path = r.ImGui_GetBuiltinPath() .. "/?.lua"
local ImGui = require "imgui" "0.9"

if r.set_action_options then r.set_action_options(1 | 2 | 4) end
local _, _, self_sec, self_cmd = r.get_action_context()
local function set_self_toggle(on)
  if self_cmd and self_cmd > 0 then
    r.SetToggleCommandState(self_sec, self_cmd, on and 1 or 0)
    r.RefreshToolbar2(self_sec, self_cmd)
  end
end
set_self_toggle(true)
BB.register_self("cmd_display")

if BB.alive("display") then
  BB.rt_set("quit_display", "1")
  BB.set("disp_wanted", "0")
  if r.set_action_options then r.set_action_options(8) end
  set_self_toggle(false)
  return
end
BB.rt_del("quit_display")
BB.set("disp_wanted", "1")
BB.ensure_startup_hook()

local C = BBD.C
local SIZES = { 75, 100, 125, 150, 200 }
local ctx
local FONTS = {}
local function init_ctx()
  ctx = ImGui.CreateContext("Board Buddy Display")
  for _, pct in ipairs(SIZES) do
    local s = pct / 100
    local f = {
      n = ImGui.CreateFont("sans-serif", math.floor(13 * s + 0.5)),
      s = ImGui.CreateFont("sans-serif", math.floor(10.5 * s + 0.5)),
      t = ImGui.CreateFont("sans-serif", math.floor(16 * s + 0.5), ImGui.FontFlags_Bold),
      b = ImGui.CreateFont("sans-serif", math.floor(19 * s + 0.5), ImGui.FontFlags_Bold),
    }
    for _, ft in pairs(f) do ImGui.Attach(ctx, ft) end
    FONTS[pct] = f
  end
end
local function scale_pct()
  local v = tonumber(BB.get("size", 100)) or 100
  for _, s in ipairs(SIZES) do if s == v then return v end end
  return 100
end

local DOCK_SEC, DOCK_KEY = "ReNo_Buddy_Dock", "BoardBuddy_Display"
local dock_next = tonumber(r.GetExtState(DOCK_SEC, DOCK_KEY)) or 0
if dock_next == 0 then dock_next = nil end
local is_docked = false

local post = nil
local function later(fn) post = fn end
local hits = {}                 -- clickable zones of the last frame { x1, y1, x2, y2, what, kind, n }
local function add_hit(x1, y1, x2, y2, what, kind, n) hits[#hits + 1] = { x1, y1, x2, y2, what = what, kind = kind, n = n } end
local want_menu = false
local quit = false
local skip_release = false
local hover_since = nil

-- a click is a release without drag (dragging moves the window)
local function released(btn)
  if not ImGui.IsWindowHovered(ctx) or not ImGui.IsMouseReleased(ctx, btn) then return false end
  local dx, dy = ImGui.GetMouseDragDelta(ctx, btn)
  return math.abs(dx) < 3 and math.abs(dy) < 3
end

local function menu()
  if want_menu then ImGui.OpenPopup(ctx, "dispmenu") want_menu = false end
  if not ImGui.BeginPopup(ctx, "dispmenu") then return end
  if ImGui.MenuItem(ctx, "Board Buddy window") then later(function() if not BB.alive("main") then BB.launch("main") end end) end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Toggle page A / B") then later(BB.toggle_page) end
  if ImGui.MenuItem(ctx, "Toggle Track / Global") then later(BB.toggle_global) end
  ImGui.Separator(ctx)
  local full = BB.get("disp_view", "full") == "full"
  if ImGui.MenuItem(ctx, "Full view (24 indicators)", nil, full) then BB.set("disp_view", full and "compact" or "full") end
  local vert = BB.get("disp_layout", "h") == "v"
  if ImGui.MenuItem(ctx, "Vertical layout", nil, vert) then BB.set("disp_layout", vert and "h" or "v") end
  local met = BB.flag("disp_meters", true)
  if ImGui.MenuItem(ctx, "Meters", nil, met) then BB.set_flag("disp_meters", not met) end
  if ImGui.MenuItem(ctx, "Dock in REAPER docker", nil, is_docked) then dock_next = is_docked and 0 or -1 end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Close Display") then quit = true BB.set("disp_wanted", "0") end
  ImGui.EndPopup(ctx)
end

---------------------------------------------------------------- drawing
local function last_text(c)
  local kind, n = BB.last()
  if not kind then return nil end
  local I = BB.info(c, kind, n)
  if I.empty then return BB.slot_name(kind, n), "empty", "", I end
  return BB.slot_name(kind, n) .. "  " .. (I.fxn or ""), I.lab or "", I.txt or "", I
end

local function draw(c, F, s)
  local acc = BBD.accent()
  local vert = BB.get("disp_layout", "h") == "v"
  local full = BB.get("disp_view", "full") == "full"
  local dl = ImGui.GetWindowDrawList(ctx)
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)

  -- name block
  local tcol = c.glob and acc or (BB.track_color(c.tr) or C.dim)
  local name = c.glob and "GLOBAL" or BB.track_name(c.tr)
  ImGui.PushFont(ctx, F.t)
  local nw = vert and 150 * s or 120 * s
  name = BBD.fit(ImGui, ctx, name, nw)
  local _, th = ImGui.CalcTextSize(ctx, name)
  ImGui.DrawList_AddRectFilled(dl, x0, y0 + 1 * s, x0 + 4 * s, y0 + th, tcol, 2)
  ImGui.DrawList_AddText(dl, x0 + 9 * s, y0, C.text, name)
  ImGui.PopFont(ctx)
  -- page badge
  local bx = x0 + 9 * s + nw + 6 * s
  local by = y0
  ImGui.PushFont(ctx, F.n)
  local bw, bh = 20 * s, th
  ImGui.DrawList_AddRectFilled(dl, bx, by, bx + bw, by + bh, acc, 3 * s)
  local pw, ph = ImGui.CalcTextSize(ctx, c.page)
  ImGui.DrawList_AddText(dl, bx + (bw - pw) / 2, by + (bh - ph) / 2, 0x111214FF, c.page)
  add_hit(bx, by, bx + bw, by + bh, "page")
  -- track / global badge
  local gx = bx + bw + 4 * s
  local gt = c.glob and "GLB" or "TRK"
  local gw = ImGui.CalcTextSize(ctx, "GLB") + 10 * s
  ImGui.DrawList_AddRectFilled(dl, gx, by, gx + gw, by + bh, c.glob and acc or C.cell, 3 * s)
  ImGui.DrawList_AddRect(dl, gx, by, gx + gw, by + bh, C.border, 3 * s, 0, 1)
  local gtw, gth = ImGui.CalcTextSize(ctx, gt)
  ImGui.DrawList_AddText(dl, gx + (gw - gtw) / 2, by + (bh - gth) / 2, c.glob and 0x111214FF or C.text, gt)
  add_hit(gx, by, gx + gw, by + bh, "tg")
  bw = gx + gw - bx
  ImGui.PopFont(ctx)

  -- last control
  local top, lab, val = last_text(c)
  local lx, ly
  if vert then lx, ly = x0, y0 + th + 6 * s else lx, ly = bx + bw + 14 * s, y0 - 1 * s end
  local lw = 170 * s
  ImGui.PushFont(ctx, F.s)
  ImGui.DrawList_AddText(dl, lx, ly, C.dim, BBD.fit(ImGui, ctx, top or "no control moved yet", lw))
  local _, sh = ImGui.CalcTextSize(ctx, "Ag")
  ImGui.PopFont(ctx)
  ImGui.PushFont(ctx, F.n)
  local line = (lab or "") .. (val ~= "" and val and ("  " .. val) or "")
  ImGui.DrawList_AddText(dl, lx, ly + sh + 1 * s, val ~= "" and acc or C.text, BBD.fit(ImGui, ctx, line, lw))
  local _, nh = ImGui.CalcTextSize(ctx, "Ag")
  ImGui.PopFont(ctx)

  local wtot, htot
  if vert then
    wtot = math.max(9 * s + nw + 6 * s + bw, lw)
    htot = (ly - y0) + sh + nh + 2 * s
  else
    wtot = (lx - x0) + lw
    htot = math.max(th, sh + nh + 1 * s)
  end

  if full then
    local lastk, lastn = BB.last()
    local iy = y0 + htot + 6 * s
    local bwid, bhei, gap = 7 * s, 18 * s, 3 * s
    local ix = x0
    if vert then
      -- 2 rows of 8 bars, then 8 LEDs
      for row = 0, 1 do
        for i = 1, 8 do
          local n = row * 8 + i
          local xx = ix + (i - 1) * (bwid + gap) + (i > 4 and 4 * s or 0)
          local yy = iy + row * (bhei + gap)
          BBD.mini_knob(ImGui, dl, xx, yy, bwid, bhei, BB.info(c, "K", n), s, lastk == "K" and lastn == n)
          add_hit(xx - gap / 2, yy - gap / 2, xx + bwid + gap / 2, yy + bhei + gap / 2, "slot", "K", n)
        end
      end
      local ly2 = iy + 2 * (bhei + gap) + 6 * s
      for i = 1, 8 do
        local xx = ix + (i - 1) * (bwid + gap) + (i > 4 and 4 * s or 0) + bwid / 2
        BBD.mini_led(ImGui, dl, xx, ly2, 3.5 * s, BB.info(c, "S", i), s, lastk == "S" and lastn == i)
        add_hit(xx - 5 * s, ly2 - 6 * s, xx + 5 * s, ly2 + 6 * s, "slot", "S", i)
      end
      htot = htot + 6 * s + 2 * (bhei + gap) + 12 * s
      wtot = math.max(wtot, 8 * (bwid + gap) + 4 * s)
    else
      -- 16 bars in one row, then the 8 LEDs on the same row
      for n = 1, 16 do
        local xx = ix + (n - 1) * (bwid + gap) + math.floor((n - 1) / 4) * 4 * s
        BBD.mini_knob(ImGui, dl, xx, iy, bwid, bhei, BB.info(c, "K", n), s, lastk == "K" and lastn == n)
        add_hit(xx - gap / 2, iy - 2 * s, xx + bwid + gap / 2, iy + bhei + 2 * s, "slot", "K", n)
      end
      local lx0 = ix + 16 * (bwid + gap) + 4 * 4 * s + 6 * s
      for i = 1, 8 do
        local xx = lx0 + (i - 1) * (9 * s) + (i > 4 and 4 * s or 0)
        BBD.mini_led(ImGui, dl, xx + 3.5 * s, iy + bhei / 2, 3.5 * s, BB.info(c, "S", i), s, lastk == "S" and lastn == i)
        add_hit(xx - 1 * s, iy - 2 * s, xx + 8 * s, iy + bhei + 2 * s, "slot", "S", i)
      end
      htot = htot + 6 * s + bhei
      wtot = math.max(wtot, (lx0 - x0) + 8 * 9 * s + 4 * s)
    end
  end

  -- meters of the board, packed: 8 columns (4 per line in the vertical layout)
  if BB.flag("disp_meters", true) and BBM.any(c.board.M) then
    local cols, gap, mh = vert and 4 or 8, 3 * s, 58 * s
    local cw = (math.max(wtot, (vert and 180 or 360) * s) - (cols - 1) * gap) / cols
    local col, my = 0, y0 + htot + 6 * s
    for _, cell in ipairs(BBM.layout(c.board.M)) do
      if cell.sl then
        local w = math.min(cell.w, cols)
        if col + w > cols then col, my = 0, my + mh + gap end
        local mx = x0 + col * (cw + gap)
        BBM.draw(ImGui, ctx, dl, F, mx, my, w * cw + (w - 1) * gap, mh, c, cell.sl, s, { mini = true })
        add_hit(mx, my, mx + w * cw + (w - 1) * gap, my + mh, "meter", "M", cell.n)
        col = col + w
      end
    end
    wtot = math.max(wtot, cols * cw + (cols - 1) * gap)
    htot = my + mh - y0
  end
  ImGui.Dummy(ctx, wtot, htot)
end

---------------------------------------------------------------- loop
local function frame()
  local c = BB.tick("display")
  hits = {}
  local pct = scale_pct()
  local s, F = pct / 100, FONTS[pct]

  ImGui.PushFont(ctx, F.n)
  ImGui.PushStyleColor(ctx, ImGui.Col_WindowBg, C.bg)
  ImGui.PushStyleColor(ctx, ImGui.Col_Border, C.border)
  ImGui.PushStyleColor(ctx, ImGui.Col_PopupBg, C.panel)
  ImGui.PushStyleColor(ctx, ImGui.Col_Text, C.text)
  ImGui.PushStyleColor(ctx, ImGui.Col_HeaderHovered, BBD.alpha(BBD.accent(), 0.55))
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 8 * s, 6 * s)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowRounding, 5 * s)

  if dock_next ~= nil then ImGui.SetNextWindowDockID(ctx, dock_next) dock_next = nil end
  local flags = ImGui.WindowFlags_NoTitleBar | ImGui.WindowFlags_NoResize | ImGui.WindowFlags_AlwaysAutoResize
    | ImGui.WindowFlags_NoScrollbar | ImGui.WindowFlags_NoScrollWithMouse | ImGui.WindowFlags_NoFocusOnAppearing
  local visible, open = ImGui.Begin(ctx, "Board Buddy Display###BBDisplay", true, flags)
  if visible then
    local d = ImGui.IsWindowDocked(ctx)
    if d ~= is_docked then
      is_docked = d
      r.SetExtState(DOCK_SEC, DOCK_KEY, d and tostring(ImGui.GetWindowDockID(ctx)) or "0", true)
    end
    draw(c, F, s)

    -- mouse
    local hovered = ImGui.IsWindowHovered(ctx)
    local mx, my = ImGui.GetMousePos(ctx)
    local function hit()
      for _, h in ipairs(hits) do
        if mx >= h[1] and mx <= h[3] and my >= h[2] and my <= h[4] then return h end
      end
      return nil
    end
    local function press_switch(n)
      BB.apply(c, "S", n, { press = true })
      BB.apply(BB.context(), "S", n, { press = false })
    end
    if hovered and ImGui.IsMouseDoubleClicked(ctx, ImGui.MouseButton_Left) then
      skip_release = true
      local h = hit()
      if h and h.what == "slot" and h.kind == "S" then press_switch(h.n)
      elseif h and h.what == "meter" then
        local sl = BB.slot(c, "M", h.n)
        local fx = sl and BB.slot_fx(c.ftr, sl)
        if fx then later(function() r.TrackFX_Show(c.ftr, fx, 3) end) end
      elseif not h then later(function() if not BB.alive("main") then BB.launch("main") end end) end
    elseif released(ImGui.MouseButton_Left) then
      if skip_release then skip_release = false
      else
        local h = hit()
        if h and h.what == "page" then later(BB.toggle_page)
        elseif h and h.what == "tg" then later(BB.toggle_global)
        elseif h and h.what == "slot" then BB.note_last(h.kind, h.n) end
      end
    end
    if released(ImGui.MouseButton_Right) then want_menu = true end
    if hovered then
      local wheel = ImGui.GetMouseWheel(ctx)
      if wheel ~= 0 then
        local kind, n = BB.last()
        if kind == "K" then BB.apply(c, "K", n, { d = wheel > 0 and 1 or -1 })
        elseif kind == "S" then press_switch(n) end
      end
      hover_since = hover_since or r.time_precise()
      if r.time_precise() - hover_since > 1.2 and not hit() then
        ImGui.SetTooltip(ctx, "Click A/B: page   Click TRK/GLB: track or global board\n"
          .. "Click a mini knob / LED: select it, then wheel = adjust (switch: press)\n"
          .. "Double-click a LED: press   Double-click elsewhere: Board Buddy   Right-click: menu")
      end
    else
      hover_since = nil
    end
    menu()
    ImGui.End(ctx)
  end
  ImGui.PopStyleVar(ctx, 2)
  ImGui.PopStyleColor(ctx, 5)
  ImGui.PopFont(ctx)
  return open
end

local function loop()
  if BB.rt("quit_display") == "1" or quit then return end
  local open = frame()
  if post then local fn = post; post = nil; fn() end
  if open and not quit then r.defer(loop) end
end

r.atexit(function()
  BB.rt_del("alive_display")
  set_self_toggle(false)
end)

init_ctx()
r.defer(loop)
