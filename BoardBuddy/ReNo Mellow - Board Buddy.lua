-- @description ReNo Mellow - Board Buddy
-- @author ReNo Mellow
-- @version 1.4
-- @about Pedal board / channel strip par piste au look RM : 16 potards + 8 switches (pages A/B) qui affichent les paramètres de plug-ins choisis, pour la dernière piste touchée ; rangée d'afficheurs (RMdelta, RMprobe, accordeur, réduction de gain, niveau) ; board global (FX du master, chaîne de monitoring, actions) ; 27 actions isolées (Knob 01-16, Switch 01-08, A/B) pour un contrôleur MIDI ou le clavier ; Display ; contrôle web (BoardBuddy.html) ; boards sauvegardés entre projets (avec ou sans FX chain). Nécessite ReaImGui.
-- @changelog Blocs libres : les potards, les switches et les afficheurs sont rangés en banques de 4 que l'on affiche, masque et déplace à la souris (bouton Blocks > Arrange blocks) ; dispositions prêtes Rows of 8, Wide (K01-08, K09-16, switches, afficheurs) et Column ; dans un docker étroit, les cases se resserrent
-- @provides
--   BB_lib.lua
--   BB_draw.lua
--   BB_meters.lua
--   BB_blocks.lua
--   BB_startup.lua
--   [main] ReNo Mellow - Board Buddy - Display.lua
--   [webinterface] reaper_www_root/BoardBuddy.html > BoardBuddy.html
--   [main] ReNo Mellow - Board Buddy - AB button.lua
--   [main] ReNo Mellow - Board Buddy - Toggle page AB.lua
--   [main] ReNo Mellow - Board Buddy - Toggle Track Global.lua
--   [main] ReNo Mellow - Board Buddy - Knob 01.lua
--   [main] ReNo Mellow - Board Buddy - Knob 02.lua
--   [main] ReNo Mellow - Board Buddy - Knob 03.lua
--   [main] ReNo Mellow - Board Buddy - Knob 04.lua
--   [main] ReNo Mellow - Board Buddy - Knob 05.lua
--   [main] ReNo Mellow - Board Buddy - Knob 06.lua
--   [main] ReNo Mellow - Board Buddy - Knob 07.lua
--   [main] ReNo Mellow - Board Buddy - Knob 08.lua
--   [main] ReNo Mellow - Board Buddy - Knob 09.lua
--   [main] ReNo Mellow - Board Buddy - Knob 10.lua
--   [main] ReNo Mellow - Board Buddy - Knob 11.lua
--   [main] ReNo Mellow - Board Buddy - Knob 12.lua
--   [main] ReNo Mellow - Board Buddy - Knob 13.lua
--   [main] ReNo Mellow - Board Buddy - Knob 14.lua
--   [main] ReNo Mellow - Board Buddy - Knob 15.lua
--   [main] ReNo Mellow - Board Buddy - Knob 16.lua
--   [main] ReNo Mellow - Board Buddy - Switch 01.lua
--   [main] ReNo Mellow - Board Buddy - Switch 02.lua
--   [main] ReNo Mellow - Board Buddy - Switch 03.lua
--   [main] ReNo Mellow - Board Buddy - Switch 04.lua
--   [main] ReNo Mellow - Board Buddy - Switch 05.lua
--   [main] ReNo Mellow - Board Buddy - Switch 06.lua
--   [main] ReNo Mellow - Board Buddy - Switch 07.lua
--   [main] ReNo Mellow - Board Buddy - Switch 08.lua
--   [data] Data/toolbar_icons/ReNo_BoardBuddy.png > toolbar_icons/ReNo_BoardBuddy.png
--   [data] Data/toolbar_icons/150/ReNo_BoardBuddy.png > toolbar_icons/150/ReNo_BoardBuddy.png
--   [data] Data/toolbar_icons/200/ReNo_BoardBuddy.png > toolbar_icons/200/ReNo_BoardBuddy.png

local r = reaper
local dir = ({ r.get_action_context() })[2]:match("^(.*[/\\])")
dofile(dir .. "BB_lib.lua")
dofile(dir .. "BB_draw.lua")
dofile(dir .. "BB_meters.lua")
dofile(dir .. "BB_blocks.lua")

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
BB.register_self("cmd_main")

-- launching the action while the window is open closes it
if BB.alive("main") then
  BB.rt_set("quit_main", "1")
  if r.set_action_options then r.set_action_options(8) end
  set_self_toggle(false)
  return
end
BB.rt_del("quit_main")

local C = BBD.C
local SIZES = { 75, 100, 125, 150, 200 }
local function scale_pct()
  local v = tonumber(BB.get("size", 100)) or 100
  for _, s in ipairs(SIZES) do if s == v then return v end end
  return 100
end

local ctx
local FONTS = {}
local function init_ctx()
  ctx = ImGui.CreateContext("Board Buddy")
  for _, pct in ipairs(SIZES) do
    local s = pct / 100
    local f = {
      n = ImGui.CreateFont("sans-serif", math.floor(13 * s + 0.5)),
      s = ImGui.CreateFont("sans-serif", math.floor(10.5 * s + 0.5)),
      t = ImGui.CreateFont("sans-serif", math.floor(17 * s + 0.5), ImGui.FontFlags_Bold),
      b = ImGui.CreateFont("sans-serif", math.floor(30 * s + 0.5), ImGui.FontFlags_Bold),
    }
    for _, ft in pairs(f) do ImGui.Attach(ctx, ft) end
    FONTS[pct] = f
  end
end

-- docking (same as the other Buddy windows): the dock id is kept between launches
local DOCK_SEC, DOCK_KEY = "ReNo_Buddy_Dock", "BoardBuddy"
local dock_next = tonumber(r.GetExtState(DOCK_SEC, DOCK_KEY)) or 0
if dock_next == 0 then dock_next = nil end
local is_docked = false

local post = nil                 -- work done after ImGui.End (assignments, dialogs)
local function later(fn) post = fn end
local menu_slot = nil            -- { kind, n } of the slot menu
local want_menu = false
local input = nil                -- text input popup { title, fields = { {label, buf} }, ok = fn(values) }
local want_input = false
local want_settings, want_board, want_blocks = false, false, false
local picking = nil              -- PromptForAction session { glob, tr, page, kind, n, field }
local drag_acc = {}
local message, message_t = nil, 0
local function say(m) message, message_t = m, r.time_precise() end

---------------------------------------------------------------- assignments
-- a fresh context for the board shown when the assignment was asked
local function ctx_of(glob, tr, page)
  local c = { glob = glob, tr = (not glob) and tr or nil, page = page }
  c.ftr = glob and r.GetMasterTrack(0) or tr
  if glob then c.board = BB.load_global() else c.board = BB.load_track(tr) end
  return c
end

local function assign(c, kind, n, sl, what)
  if not c.glob and not r.ValidatePtr2(0, c.tr, "MediaTrack*") then return end
  if not c.glob then r.Undo_BeginBlock() end
  BB.set_slot(c, kind, n, sl)
  BB.save(c)
  BB.reset_pickup(kind, n)
  if not c.glob then
    r.Undo_EndBlock("Board Buddy: " .. (what or "assign") .. " " .. BB.slot_name(kind, n), -1)
  end
end

local function modify(c, kind, n, fn, what)
  local sl = BB.slot(c, kind, n)
  if not sl then return end
  local copy = {}
  for k, v in pairs(sl) do copy[k] = v end
  fn(copy)
  assign(c, kind, n, copy, what)
end

local function start_pick(c, kind, n, field)
  if not r.PromptForAction then
    say("Your REAPER version cannot pick actions here: use \"Type action ID...\".")
    return
  end
  picking = { glob = c.glob, tr = c.tr, page = c.page, kind = kind, n = n, field = field }
  r.PromptForAction(1, 0, 0)
end

local function set_action(c, kind, n, field, cmdstr)
  local sl = BB.slot(c, kind, n)
  local new = {}
  if sl and (sl.t == "act" or sl.t == "act2") then for k, v in pairs(sl) do new[k] = v end end
  if kind == "K" then
    new.t = "act2"
    new[field] = cmdstr
    if not new.lab or new.lab == "" or new.auto_lab then
      new.lab = BB.cmd_text(cmdstr)
      new.auto_lab = true
    end
  else
    new.t, new.cmd = "act", cmdstr
    if not sl or sl.t ~= "act" or sl.auto_lab or not new.lab then
      new.lab = BB.cmd_text(cmdstr)
      new.auto_lab = true
    end
  end
  assign(c, kind, n, new, "set action")
end

local function poll_pick()
  if not picking then return end
  local id = r.PromptForAction(0, 0, 0)
  if id == 0 then return end
  r.PromptForAction(-1, 0, 0)
  local p = picking
  picking = nil
  if id > 0 then
    local c = ctx_of(p.glob, p.tr, p.page)
    set_action(c, p.kind, p.n, p.field, BB.cmd_name(id))
  end
end

local function ask(title, fields, ok)
  input = { title = title, fields = fields, ok = ok, first = true }
  want_input = true
end

---------------------------------------------------------------- slot menu
local function fx_param_menu(c, kind, n)
  local tr = c.ftr
  for _, fx in ipairs(BB.list_fx(tr)) do
    local label = BB.fx_short(tr, fx) .. BB.chain_suffix(tr, fx)
    if ImGui.BeginMenu(ctx, label .. "##fx" .. fx) then
      for p = 0, r.TrackFX_GetNumParams(tr, fx) - 1 do
        if ImGui.MenuItem(ctx, BB.param_name(tr, fx, p) .. "##p" .. p) then
          later(function() assign(c, kind, n, BB.make_param_slot(tr, fx, p, kind)) end)
        end
      end
      ImGui.EndMenu(ctx)
    end
  end
end

local function slot_menu(c)
  if not ImGui.BeginPopup(ctx, "slotmenu") then return end
  local kind, n = menu_slot.kind, menu_slot.n
  local sl = BB.slot(c, kind, n)
  local I = BB.info(c, kind, n)
  ImGui.TextDisabled(ctx, BB.slot_name(kind, n) .. (c.glob and "  -  global board" or "  -  " .. BB.track_name(c.tr)))
  ImGui.Separator(ctx)

  -- FX parameters: the track, or the master FX / monitoring FX for the global board
  local tr = c.ftr
  local lfx, lp = BB.last_touched(tr)
  if lfx then
    local t = "Assign last touched: " .. BB.fx_short(tr, lfx) .. BB.chain_suffix(tr, lfx) .. " / " .. BB.param_name(tr, lfx, lp)
    if ImGui.MenuItem(ctx, t) then later(function() assign(c, kind, n, BB.make_param_slot(tr, lfx, lp, kind)) end) end
  else
    ImGui.BeginDisabled(ctx)
    ImGui.MenuItem(ctx, "Assign last touched (" .. tostring(lp) .. ")")
    ImGui.EndDisabled(ctx)
  end
  local nofx = #BB.list_fx(tr) == 0
  local where = c.glob and "master / monitoring FX" or "this track"
  if nofx then
    ImGui.BeginDisabled(ctx)
    ImGui.MenuItem(ctx, "Assign parameter (no FX on " .. where .. ")")
    ImGui.EndDisabled(ctx)
  elseif ImGui.BeginMenu(ctx, c.glob and "Assign parameter (master / monitoring FX)" or "Assign parameter") then
    fx_param_menu(c, kind, n)
    ImGui.EndMenu(ctx)
  end
  if kind == "S" and not nofx and ImGui.BeginMenu(ctx, "FX bypass") then
    for _, fx in ipairs(BB.list_fx(tr)) do
      if ImGui.MenuItem(ctx, BB.fx_short(tr, fx) .. BB.chain_suffix(tr, fx) .. "##b" .. fx) then
        later(function() assign(c, "S", n, BB.make_bypass_slot(tr, fx)) end)
      end
    end
    ImGui.EndMenu(ctx)
  end

  -- REAPER actions: switches everywhere, knobs on the global board (one action per direction)
  if kind == "S" then
    ImGui.Separator(ctx)
    if ImGui.MenuItem(ctx, "Pick action...") then later(function() start_pick(c, "S", n, "cmd") end) end
    if ImGui.MenuItem(ctx, "Type action ID...") then
      ask("Command ID (e.g. 40044 or _RS1234...)", { { "Action", sl and sl.cmd or "" } },
        function(v) if v[1] ~= "" then set_action(c, "S", n, "cmd", v[1]) end end)
    end
  elseif c.glob then
    ImGui.Separator(ctx)
    if ImGui.MenuItem(ctx, "Pick action: turn right...") then later(function() start_pick(c, "K", n, "up") end) end
    if ImGui.MenuItem(ctx, "Pick action: turn left...") then later(function() start_pick(c, "K", n, "dn") end) end
    if ImGui.MenuItem(ctx, "Type action IDs...") then
      local cur = sl and sl.t == "act2" and sl or {}
      ask("Command IDs (e.g. 40112 or _RS1234...)", { { "Turn right", cur.up or "" }, { "Turn left", cur.dn or "" } },
        function(v)
          if v[1] ~= "" then set_action(c, "K", n, "up", v[1]) end
          if v[2] ~= "" then set_action(ctx_of(c.glob, c.tr, c.page), "K", n, "dn", v[2]) end
        end)
    end
  end

  if sl then
    ImGui.Separator(ctx)
    if kind == "S" and sl.t == "p" and ImGui.BeginMenu(ctx, "Mode") then
      for _, m in ipairs({ { "toggle", "Toggle (on / off)" }, { "cycle", "Cycle (next value)" }, { "mom", "Momentary (hold)" } }) do
        if ImGui.MenuItem(ctx, m[2], nil, (sl.m or "toggle") == m[1]) then
          later(function() modify(c, "S", n, function(x) x.m = m[1] end, "mode") end)
        end
      end
      ImGui.EndMenu(ctx)
    end
    if kind == "K" and sl.t == "p" and I.fx then
      if ImGui.MenuItem(ctx, "Type value...") then
        local _, txt = r.TrackFX_GetFormattedParamValue(c.ftr, I.fx, sl.p)
        ask("Value of " .. (sl.lab or ""), { { "Value", txt or "" } }, function(v) BB.type_value(c, n, v[1]) end)
      end
    end
    if ImGui.MenuItem(ctx, "Rename...") then
      ask("Label of " .. BB.slot_name(kind, n), { { "Label", sl.lab or "" } },
        function(v) modify(c, kind, n, function(x) x.lab = v[1]; x.auto_lab = nil end, "rename") end)
    end
    if I.fx and ImGui.MenuItem(ctx, "Show FX") then later(function() r.TrackFX_Show(c.ftr, I.fx, 3) end) end
    if ImGui.MenuItem(ctx, "Clear slot") then later(function() assign(c, kind, n, nil, "clear") end) end
  end
  ImGui.EndPopup(ctx)
end

---------------------------------------------------------------- meter menu
local function set_meter(c, n, src) later(function() assign(c, "M", n, BBM.make(c, src), "meter") end) end

local function auto_fill(c)
  later(function()
    if not c.glob then r.Undo_BeginBlock() end
    local added = BBM.auto_fill(c, BBK.meter_mode(), BBK.meter_shown)
    if added > 0 then BB.save(c) end
    if not c.glob then r.Undo_EndBlock("Board Buddy: fill the meter row", added > 0 and -1 or 0) end
    say(added > 0 and (added .. " meter(s) added.") or "Nothing to add: no RMdelta (OUT), RMprobe, tuner or gain reduction found, or no free space.")
  end)
end

local meter_n = nil
local want_meter_menu = false
local function meter_menu(c)
  if want_meter_menu then ImGui.OpenPopup(ctx, "metermenu") want_meter_menu = false end
  if not meter_n or not ImGui.BeginPopup(ctx, "metermenu") then return end
  local n = meter_n
  local sl = BB.slot(c, "M", n)
  ImGui.TextDisabled(ctx, "Meter " .. n .. (c.glob and "  -  global board" or "  -  " .. BB.track_name(c.tr)))
  ImGui.Separator(ctx)
  if ImGui.BeginMenu(ctx, "Assign meter") then
    for i, src in ipairs(BBM.sources(c)) do
      if ImGui.MenuItem(ctx, src.name .. "##src" .. i) then set_meter(c, n, src) end
    end
    ImGui.EndMenu(ctx)
  end
  if ImGui.MenuItem(ctx, "Fill the row automatically") then auto_fill(c) end
  if sl then
    ImGui.Separator(ctx)
    local styles = BBM.STYLES[sl.mk]
    if styles and ImGui.BeginMenu(ctx, "Style") then
      for _, st in ipairs(styles) do
        if ImGui.MenuItem(ctx, st[2], nil, sl.st == st[1]) then
          later(function() modify(c, "M", n, function(x)
            if x.w == BBM.def_width(x.mk, x.st) then x.w = BBM.def_width(x.mk, st[1]) end
            x.st = st[1]
          end, "meter style") end)
        end
      end
      ImGui.EndMenu(ctx)
    end
    if ImGui.BeginMenu(ctx, "Width") then
      for _, w in ipairs({ 1, 2, 3, 4, 6, 8 }) do
        local fits, name = n + w - 1 <= BBM.N, w .. (w > 1 and " columns" or " column")
        local mode = BBK.meter_mode()
        if mode ~= "row" then
          -- a meter stops at the end of its block, or takes both when they are one above the other
          fits = n + w - 1 <= (n > 4 and 8 or 4) or (mode == "stack" and n == 1 and w == 8)
          if w == 8 then name = "Both blocks (4 x 2)" end
        end
        if fits and ImGui.MenuItem(ctx, name, nil, sl.w == w) then
          later(function() modify(c, "M", n, function(x) x.w = w end, "meter width") end)
        end
      end
      ImGui.EndMenu(ctx)
    end
    if ImGui.MenuItem(ctx, "Rename...") then
      ask("Label of meter " .. n .. " (empty = automatic)", { { "Label", sl.lab or "" } },
        function(v) modify(c, "M", n, function(x) x.lab = v[1] ~= "" and v[1] or nil end, "rename") end)
    end
    local fx = BB.slot_fx(c.ftr, sl)
    if fx and ImGui.MenuItem(ctx, "Show FX") then later(function() r.TrackFX_Show(c.ftr, fx, 3) end) end
    if ImGui.MenuItem(ctx, "Clear meter") then later(function() assign(c, "M", n, nil, "clear") end) end
  end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Hide this block") then later(function() BBK.show(n > 4 and "M2" or "M1", false) end) end
  ImGui.EndPopup(ctx)
end

---------------------------------------------------------------- popups
local function input_popup()
  if want_input then ImGui.OpenPopup(ctx, "inputpop") want_input = false end
  if not ImGui.BeginPopup(ctx, "inputpop") then return end
  if not input then ImGui.CloseCurrentPopup(ctx) ImGui.EndPopup(ctx) return end
  ImGui.Text(ctx, input.title)
  local enter = false
  for i, f in ipairs(input.fields) do
    if input.first and i == 1 then ImGui.SetKeyboardFocusHere(ctx) end
    ImGui.SetNextItemWidth(ctx, 260)
    local e
    e, f[2] = ImGui.InputText(ctx, f[1] .. "##in" .. i, f[2], ImGui.InputTextFlags_EnterReturnsTrue)
    if e then enter = true end
  end
  input.first = false
  if ImGui.Button(ctx, "OK") or enter then
    local vals = {}
    for i, f in ipairs(input.fields) do vals[i] = f[2] end
    local ok = input.ok
    later(function() ok(vals) end)
    input = nil
    ImGui.CloseCurrentPopup(ctx)
  end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Cancel") or ImGui.IsKeyPressed(ctx, ImGui.Key_Escape) then
    input = nil
    ImGui.CloseCurrentPopup(ctx)
  end
  ImGui.EndPopup(ctx)
end

local function combo(label, key, items, default)
  local cur = BB.get(key, default)
  local idx = 0
  local names = {}
  for i, it in ipairs(items) do
    names[#names + 1] = it[2]
    if it[1] == cur then idx = i - 1 end
  end
  ImGui.SetNextItemWidth(ctx, 170)
  local ch, v = ImGui.Combo(ctx, label, idx, table.concat(names, "\0") .. "\0")
  if ch then BB.set(key, items[v + 1][1]) end
end

local function check(label, key, default)
  local ch, v = ImGui.Checkbox(ctx, label, BB.flag(key, default))
  if ch then BB.set_flag(key, v) end
end

local arrange = false      -- the window shows the grid of blocks

local function settings_popup()
  if want_settings then ImGui.OpenPopup(ctx, "settings") want_settings = false end
  if not ImGui.BeginPopup(ctx, "settings") then return end
  ImGui.TextDisabled(ctx, "Board Buddy " .. BB.VERSION)
  ImGui.Separator(ctx)
  combo("A/B button", "ab_mode", { { "pages", "Pages A / B" }, { "tg", "Track / Global" } }, "pages")
  if ImGui.IsItemHovered(ctx) then
    ImGui.SetTooltip(ctx, "What the \"AB button\" action and a click on the Display do.\n"
      .. "The other one: right-click on the Display, or its own action.")
  end
  combo("Colour", "color", { { "green", "Green" }, { "orange", "Orange" } }, "green")
  combo("Size", "size", { { "75", "75 %" }, { "100", "100 %" }, { "125", "125 %" }, { "150", "150 %" }, { "200", "200 %" } }, "100")
  if ImGui.Button(ctx, "Arrange blocks...") then
    arrange = true
    ImGui.CloseCurrentPopup(ctx)
  end
  ImGui.Separator(ctx)
  ImGui.TextDisabled(ctx, "MIDI")
  check("Pickup (soft takeover) for absolute knobs", "pickup", true)
  combo("Encoder / wheel step", "enc_step", { { "fine", "Fine (0.5 %)" }, { "normal", "Normal (1 %)" }, { "coarse", "Coarse (2.5 %)" } }, "normal")
  check("Reverse encoders", "enc_rev", false)
  ImGui.Separator(ctx)
  ImGui.TextDisabled(ctx, "Display")
  combo("View", "disp_view", { { "full", "Full (24 indicators)" }, { "compact", "Compact (last control)" } }, "full")
  combo("Layout", "disp_layout", { { "h", "Horizontal" }, { "v", "Vertical" } }, "h")
  check("Meters in the Display", "disp_meters", true)
  check("Reopen the Display when REAPER starts", "disp_startup", true)
  if ImGui.Button(ctx, BB.alive("display") and "Close Display" or "Open Display") then
    later(function() BB.launch("display") end)
  end
  ImGui.Separator(ctx)
  ImGui.TextDisabled(ctx, "Web control (phone / tablet)")
  ImGui.TextWrapped(ctx, "Preferences > Control/OSC/web > Add > Web browser interface,\nthen open http://<computer IP>:<port>/BoardBuddy.html")
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Dock in REAPER docker", nil, is_docked) then dock_next = is_docked and 0 or -1 end
  ImGui.EndPopup(ctx)
end

local function copy_page(c, from, to)
  if not c.glob then r.Undo_BeginBlock() end
  c.board[to] = BB.unser(BB.ser(c.board[from])) or { k = {}, s = {} }
  BB.save(c)
  if not c.glob then r.Undo_EndBlock("Board Buddy: copy page " .. from .. " to " .. to, -1) end
end

local function save_named(c, name, with_chain)
  name = BB.safe_name(name)
  if name == "" then return end
  if r.file_exists(BB.lib_path(name))
    and r.MB("A board named \"" .. name .. "\" already exists. Replace it?", "Board Buddy", 1) ~= 1 then return end
  if BB.save_lib(c, name, with_chain) then say("Board saved: " .. name)
  else say("Could not write " .. BB.lib_path(name)) end
end

local function load_saved(c, e)
  if e.chain and not c.glob then
    local n = #BB.targets(c)
    local msg = "Load \"" .. e.name .. "\"?\n\nIts FX chain replaces the FX of " .. (n > 1 and (n .. " tracks (this one + the selected tracks).") or "this track.")
    if r.MB(msg, "Board Buddy", 1) ~= 1 then return end
  end
  if BB.load_lib(c, e.file) then say("Board loaded: " .. e.name) else say("Could not read " .. e.file) end
end

local function board_popup(c)
  if want_board then ImGui.OpenPopup(ctx, "boardmenu") want_board = false end
  if not ImGui.BeginPopup(ctx, "boardmenu") then return end
  -- saved boards (all projects)
  if not c.glob and ImGui.MenuItem(ctx, "Save board + FX chain...") then
    ask("Save board + FX chain as", { { "Name", BB.track_name(c.tr) } }, function(v) save_named(c, v[1], true) end)
  end
  if ImGui.MenuItem(ctx, c.glob and "Save global board..." or "Save board only...") then
    ask("Save board as", { { "Name", c.glob and "Global" or BB.track_name(c.tr) } }, function(v) save_named(c, v[1], false) end)
  end
  local saved = BB.list_saved()
  if #saved == 0 then
    ImGui.BeginDisabled(ctx) ImGui.MenuItem(ctx, "Load board (none saved)") ImGui.EndDisabled(ctx)
  else
    if ImGui.BeginMenu(ctx, "Load board") then
      for i, e in ipairs(saved) do
        local tag = e.chain and "   [+ FX chain]" or (e.kind == "global" and "   [global]" or "")
        if ImGui.MenuItem(ctx, e.name .. tag .. "##l" .. i) then later(function() load_saved(c, e) end) end
      end
      ImGui.EndMenu(ctx)
    end
    if ImGui.BeginMenu(ctx, "Delete saved board") then
      for i, e in ipairs(saved) do
        if ImGui.MenuItem(ctx, e.name .. "##d" .. i) then
          later(function()
            if r.MB("Delete the saved board \"" .. e.name .. "\"?", "Board Buddy", 1) == 1 then os.remove(e.file) end
          end)
        end
      end
      ImGui.EndMenu(ctx)
    end
  end
  if ImGui.MenuItem(ctx, "Open boards folder") then
    later(function()
      r.RecursiveCreateDirectory(BB.LIB, 0)
      if r.CF_ShellExecute then r.CF_ShellExecute(BB.LIB) else say(BB.LIB) end
    end)
  end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Copy board") then later(function() BB.copy_board(c) say("Board copied.") end) end
  local label = c.glob and "Paste board" or "Paste board (this track + selected tracks)"
  if ImGui.MenuItem(ctx, label, nil, false, BB.has_clip()) then later(function() BB.paste_board(c) end) end
  ImGui.Separator(ctx)
  local other = c.page == "A" and "B" or "A"
  if ImGui.MenuItem(ctx, "Copy page " .. c.page .. " to page " .. other) then
    later(function() copy_page(c, c.page, other) end)
  end
  if ImGui.MenuItem(ctx, "Clear page " .. c.page) then
    later(function()
      if not c.glob then r.Undo_BeginBlock() end
      c.board[c.page] = { k = {}, s = {} }
      BB.save(c)
      if not c.glob then r.Undo_EndBlock("Board Buddy: clear page", -1) end
    end)
  end
  if ImGui.MenuItem(ctx, "Clear the meter row", nil, false, BBM.any(c.board.M)) then
    later(function()
      if not c.glob then r.Undo_BeginBlock() end
      c.board.M = {}
      BB.save(c)
      if not c.glob then r.Undo_EndBlock("Board Buddy: clear the meter row", -1) end
    end)
  end
  if ImGui.MenuItem(ctx, "Clear board (A, B and meters)") then
    later(function()
      if r.MB("Clear the whole board (pages A and B, meters)?", "Board Buddy", 1) ~= 1 then return end
      if not c.glob then r.Undo_BeginBlock() end
      c.board = BB.new_board()
      BB.save(c)
      if not c.glob then r.Undo_EndBlock("Board Buddy: clear board", -1) end
    end)
  end
  ImGui.EndPopup(ctx)
end

---------------------------------------------------------------- header
local function seg_button(label, active, w, enabled)
  local acc = BBD.accent()
  if active then
    ImGui.PushStyleColor(ctx, ImGui.Col_Button, acc)
    ImGui.PushStyleColor(ctx, ImGui.Col_ButtonHovered, BBD.lighten(acc, 20))
    ImGui.PushStyleColor(ctx, ImGui.Col_ButtonActive, acc)
    ImGui.PushStyleColor(ctx, ImGui.Col_Text, 0x111214FF)
  end
  if enabled == false then ImGui.BeginDisabled(ctx) end
  local pressed = ImGui.Button(ctx, label, w, 0)
  if enabled == false then ImGui.EndDisabled(ctx) end
  if active then ImGui.PopStyleColor(ctx, 4) end
  return pressed
end

local function header(c, F, s, width)
  local dl = ImGui.GetWindowDrawList(ctx)
  local x, y = ImGui.GetCursorScreenPos(ctx)
  local tcol = c.glob and BBD.accent() or (BB.track_color(c.tr) or C.dim)
  ImGui.DrawList_AddRectFilled(dl, x, y + 2 * s, x + 6 * s, y + 24 * s, tcol, 2)
  ImGui.SetCursorScreenPos(ctx, x + 12 * s, y)
  ImGui.PushFont(ctx, F.t)
  local title = c.glob and "GLOBAL BOARD" or BB.track_name(c.tr)
  -- narrow window: the buttons go on their own line
  local stacked = width < 640 * s
  ImGui.Text(ctx, BBD.fit(ImGui, ctx, title, stacked and width - 16 * s or width - 420 * s))
  ImGui.PopFont(ctx)

  -- right side: A B | TRACK GLOBAL | Board | Settings
  local k = math.min(1, width / (384 * s))      -- narrow docker: narrower buttons
  local bw = 30 * s * k
  local tw = 64 * s * k
  local mw = 60 * s * k
  local total = bw * 2 + tw * 2 + mw + 58 * s + 26 * s + 6 * 8 * s
  if not stacked then ImGui.SameLine(ctx, math.max(0, width - total)) end
  if seg_button("A", c.page == "A", bw) then later(function() if c.page ~= "A" then BB.toggle_page() end end) end
  ImGui.SameLine(ctx, 0, 2 * s)
  if seg_button("B", c.page == "B", bw) then later(function() if c.page ~= "B" then BB.toggle_page() end end) end
  ImGui.SameLine(ctx, 0, 10 * s * k)
  local touched = r.GetLastTouchedTrack() ~= nil
  if seg_button("TRACK", not c.glob, tw, touched) then
    later(function() BB.set("force_global", "0") end)
  end
  ImGui.SameLine(ctx, 0, 2 * s)
  if seg_button("GLOBAL", c.glob, tw) then later(function() BB.set("force_global", "1") end) end
  ImGui.SameLine(ctx, 0, 10 * s * k)
  if seg_button("Blocks", arrange, mw) then
    if arrange then arrange = false else want_blocks = true end
  end
  if ImGui.IsItemHovered(ctx) then
    ImGui.SetTooltip(ctx, arrange and "Back to the board" or "Show, hide and arrange the blocks of 4")
  end
  ImGui.SameLine(ctx, 0, 10 * s * k)
  if ImGui.Button(ctx, "Board", 58 * s * k, 0) then want_board = true end
  ImGui.SameLine(ctx, 0, 4 * s)
  if ImGui.Button(ctx, "...", 26 * s, 0) then want_settings = true end
  if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, "Settings") end

  -- status line
  ImGui.PushFont(ctx, F.s)
  local status
  if arrange then
    status = "Drag a block to move it, drop it on another one to swap them"
  elseif r.time_precise() - message_t < 4 and message then
    status = message
  elseif BB.rt("waiting") and r.time_precise() - (tonumber(BB.rt("last_t")) or 0) < 1.5 then
    status = BB.rt("waiting") .. ": move the control past the current value to pick it up"
  elseif picking then
    status = "Pick an action in the Actions window, then press Select / close..."
  elseif c.glob then
    status = c.forced and "Global board (forced): click TRACK to follow the last touched track"
      or "No track touched: global board (master / monitoring FX, actions)"
  else
    status = "Page " .. c.page .. "  -  right-click a slot to assign it, double-click an empty slot = last touched parameter"
  end
  ImGui.TextColored(ctx, C.dim, BBD.fit(ImGui, ctx, status, width))
  ImGui.PopFont(ctx)
end

---------------------------------------------------------------- the board
local function open_menu(kind, n) menu_slot = { kind = kind, n = n } want_menu = true end

local function slot_widget(c, kind, n, x, y, w, h, F, s, lastk, lastn)
  ImGui.SetCursorScreenPos(ctx, x, y)
  ImGui.InvisibleButton(ctx, "##" .. kind .. n, w, h)
  local hover, active = ImGui.IsItemHovered(ctx), ImGui.IsItemActive(ctx)
  local I = BB.info(c, kind, n)
  local sl = I.sl
  local dbl = hover and ImGui.IsMouseDoubleClicked(ctx, ImGui.MouseButton_Left)

  if hover and ImGui.IsMouseClicked(ctx, ImGui.MouseButton_Right) then open_menu(kind, n) end

  if I.empty then
    if dbl then
      local fx, p = BB.last_touched(c.ftr)
      if fx then later(function() assign(c, kind, n, BB.make_param_slot(c.ftr, fx, p, kind)) end)
      else say(p) end
    end
    if hover then
      ImGui.SetTooltip(ctx, "Right-click: assign\nDouble-click: assign the last touched parameter"
        .. (c.glob and " (master or monitoring FX)" or ""))
    end
  elseif kind == "K" then
    local ctrl = (ImGui.GetKeyMods(ctx) & ImGui.Mod_Ctrl) ~= 0
    local fine = (ImGui.GetKeyMods(ctx) & ImGui.Mod_Shift) ~= 0
    if (dbl or (ctrl and ImGui.IsItemClicked(ctx, ImGui.MouseButton_Left))) and sl.t == "p" and I.fx then
      local _, txt = r.TrackFX_GetFormattedParamValue(c.ftr, I.fx, sl.p)
      ask("Value of " .. (sl.lab or ""), { { "Value", txt or "" } }, function(v) BB.type_value(c, n, v[1]) end)
    elseif active and ImGui.IsMouseDragging(ctx, ImGui.MouseButton_Left, 1) then
      local _, dy = ImGui.GetMouseDelta(ctx)
      if dy ~= 0 then
        if sl.t == "act2" then
          drag_acc[n] = (drag_acc[n] or 0) - dy
          local stepp = 12 * s
          while math.abs(drag_acc[n]) >= stepp do
            local d = drag_acc[n] > 0 and 1 or -1
            BB.apply(c, "K", n, { d = d })
            drag_acc[n] = drag_acc[n] - d * stepp
          end
        else
          BB.apply(c, "K", n, { dn = -dy * (fine and 0.001 or 0.005) / s })
        end
      end
    end
    if hover then
      local wheel = ImGui.GetMouseWheel(ctx)
      if wheel ~= 0 then BB.apply(c, "K", n, { d = wheel > 0 and 1 or -1 }) end
    end
  else
    if ImGui.IsItemActivated(ctx) then
      BB.apply(c, "S", n, { press = true })
    elseif ImGui.IsItemDeactivated(ctx) then
      BB.apply(c, "S", n, { press = false })
    end
  end

  if hover and not I.empty then
    local tip = (I.fxn or "") .. "  -  " .. (I.lab or "")
    if sl.t == "act" then tip = BB.cmd_text(sl.cmd)
    elseif sl.t == "act2" then tip = "Right: " .. BB.cmd_text(sl.up) .. "\nLeft: " .. BB.cmd_text(sl.dn) end
    if kind == "K" and sl.t == "p" then tip = tip .. "\nDrag / wheel = adjust (Shift = fine), double-click = type a value" end
    if kind == "S" and sl.t == "p" then tip = tip .. "\nMode: " .. (sl.m or "toggle") end
    ImGui.SetTooltip(ctx, tip)
  end

  local dl = ImGui.GetWindowDrawList(ctx)
  BBD.cell(ImGui, ctx, dl, F, x, y, w, h, I, s,
    { hover = hover, active = active, glob = c.glob, last = (lastk == kind and lastn == n) })
end

local function meter_widget(c, n, sl, x, y, w, h, F, s)
  ImGui.SetCursorScreenPos(ctx, x, y)
  ImGui.InvisibleButton(ctx, "##M" .. n, w, h)
  local hover = ImGui.IsItemHovered(ctx)
  local dbl = hover and ImGui.IsMouseDoubleClicked(ctx, ImGui.MouseButton_Left)
  if hover and ImGui.IsMouseClicked(ctx, ImGui.MouseButton_Right) then meter_n = n want_meter_menu = true end
  local D = BBM.draw(ImGui, ctx, ImGui.GetWindowDrawList(ctx), F, x, y, w, h, c, sl, s, { hover = hover })
  if not sl then
    if dbl then
      local src = BBM.unused(c)[1]
      if src then set_meter(c, n, src)
      else say("Nothing more to show here: right-click for the full list.") end
    end
    if hover then ImGui.SetTooltip(ctx, "Right-click: assign a meter\nDouble-click: next meter found on this track") end
  elseif hover then
    if dbl and D and D.fx then later(function() r.TrackFX_Show(c.ftr, D.fx, 3) end) end
    ImGui.SetTooltip(ctx, (sl.mk == "trk" and "Track level" or (sl.fxn or "")) .. "\nRight-click: style, width..."
      .. (sl.mk ~= "trk" and "   Double-click: show the plug-in" or ""))
  end
end

local function board(c, F, s, cw0)
  local cw, gap = math.floor(cw0 * s), BBK.GAP * s
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)
  local lastk, lastn = BB.last()
  local at, w, h = BBK.place(cw, s)
  if h == 0 then
    ImGui.TextColored(ctx, C.dim, "All the blocks are hidden.")
    if ImGui.Button(ctx, "Show all") then later(BBK.show_all) end
    ImGui.Dummy(ctx, w, 1)
    return
  end
  for _, b in ipairs(BBK.LIST) do
    local p = at[b.id]
    if p and b.kind ~= "M" then
      for i = 1, 4 do
        slot_widget(c, b.kind, b.from + i, x0 + p.x + (i - 1) * (cw + gap), y0 + p.y, cw, p.h, F, s, lastk, lastn)
      end
    end
  end
  for _, cell in ipairs(BBM.layout(c.board.M, BBK.meter_mode())) do
    local a = at[cell.n > 4 and "M2" or "M1"]
    if a then
      local last = cell.n + cell.w - 1
      local b = at[last > 4 and "M2" or "M1"]
      local x1, x2 = a.x + ((cell.n - 1) % 4) * (cw + gap), b.x + ((last - 1) % 4) * (cw + gap) + cw
      meter_widget(c, cell.n, cell.sl, x0 + x1, y0 + a.y, x2 - x1, b.y + b.h - a.y, F, s)
    end
  end
  ImGui.SetCursorScreenPos(ctx, x0, y0 + h + 4 * s)
  ImGui.Dummy(ctx, w, 1)
end

---------------------------------------------------------------- blocks: menu and grid
local function blocks_popup()
  if want_blocks then ImGui.OpenPopup(ctx, "blocks") want_blocks = false end
  if not ImGui.BeginPopup(ctx, "blocks") then return end
  local P = BBK.get()
  ImGui.TextDisabled(ctx, "Blocks shown")
  for i, b in ipairs(BBK.LIST) do
    local ch, v = ImGui.Checkbox(ctx, b.name .. "   " .. b.sub .. "##b" .. i, P[b.id].on)
    if ch then later(function() BBK.show(b.id, v) end) end
  end
  if ImGui.MenuItem(ctx, "Show all") then later(BBK.show_all) end
  ImGui.Separator(ctx)
  ImGui.TextDisabled(ctx, "Ready-made layouts")
  for i, pr in ipairs(BBK.PRESETS) do
    if ImGui.MenuItem(ctx, pr[1] .. "##p" .. i) then later(function() BBK.preset(i) end) end
  end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Arrange blocks...") then arrange = true end
  ImGui.EndPopup(ctx)
end

local drag = nil     -- { id, dx, dy, eye } block held in the grid
local function arrange_view(F, s)
  for i, pr in ipairs(BBK.PRESETS) do
    if i > 1 then ImGui.SameLine(ctx, 0, 4 * s) end
    if ImGui.Button(ctx, pr[1] .. "##a" .. i) then later(function() BBK.preset(i) end) end
  end
  ImGui.SameLine(ctx, 0, 14 * s)
  if ImGui.Button(ctx, "Show all") then later(BBK.show_all) end
  ImGui.SameLine(ctx, 0, 4 * s)
  if seg_button("Done", true, 56 * s) then later(function() arrange = false end) end
  ImGui.Dummy(ctx, 1, 4 * s)

  local P = BBK.get()
  local nx, ny = BBK.extent(P)
  nx, ny = math.min(nx + 1, BBK.MAX), math.min(ny + 1, BBK.MAX)     -- one free column and line
  local tw, th, g = 132 * s, 46 * s, 6 * s
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)
  local dl = ImGui.GetWindowDrawList(ctx)
  local mx, my = ImGui.GetMousePos(ctx)
  local cx, cy = math.floor((mx - x0) / (tw + g)) + 1, math.floor((my - y0) / (th + g)) + 1
  local inside = mx >= x0 and my >= y0 and cx <= nx and cy <= ny
  local acc = BBD.accent()

  local function tile(b, p, x, y, ghost)
    local on = p.on
    ImGui.DrawList_AddRectFilled(dl, x, y, x + tw, y + th, ghost and BBD.lighten(C.cell, 24) or on and C.cell or C.cell_empty, 6 * s)
    ImGui.DrawList_AddRect(dl, x, y, x + tw, y + th, ghost and acc or on and C.border or C.border_dim, 6 * s, 0, 1)
    ImGui.DrawList_AddRectFilled(dl, x, y + 6 * s, x + 3 * s, y + th - 6 * s, on and acc or C.dimmer, 1)
    ImGui.DrawList_AddText(dl, x + 11 * s, y + 6 * s, on and C.text or C.dimmer, b.name)
    ImGui.PushFont(ctx, F.s)
    ImGui.DrawList_AddText(dl, x + 11 * s, y + 25 * s, on and C.dim or C.dimmer, on and b.sub or "hidden")
    ImGui.PopFont(ctx)
    -- show / hide switch
    local ex, ey = x + tw - 30 * s, y + th - 19 * s
    ImGui.DrawList_AddRectFilled(dl, ex, ey, ex + 22 * s, ey + 11 * s, on and acc or C.led_off, 5.5 * s)
    ImGui.DrawList_AddCircleFilled(dl, ex + (on and 16.5 or 5.5) * s, ey + 5.5 * s, 4 * s, on and C.knob_edge or C.dim, 16)
  end

  -- free places
  for yy = 1, ny do
    for xx = 1, nx do
      local x, y = x0 + (xx - 1) * (tw + g), y0 + (yy - 1) * (th + g)
      local target = drag and not drag.eye and inside and cx == xx and cy == yy
      ImGui.DrawList_AddRect(dl, x, y, x + tw, y + th, target and acc or C.border_dim, 6 * s, 0, target and 2 or 1)
    end
  end
  for _, b in ipairs(BBK.LIST) do
    local p = P[b.id]
    local x, y = x0 + (p.x - 1) * (tw + g), y0 + (p.y - 1) * (th + g)
    ImGui.SetCursorScreenPos(ctx, x, y)
    ImGui.InvisibleButton(ctx, "##blk" .. b.id, tw, th)
    local eye = mx >= x + tw - 36 * s and my >= y + th - 24 * s
    if ImGui.IsItemHovered(ctx) and not drag then
      ImGui.SetTooltip(ctx, eye and (p.on and "Hide this block" or "Show this block") or "Drag to move")
    end
    if ImGui.IsItemActivated(ctx) then drag = { id = b.id, dx = mx - x, dy = my - y, eye = eye } end
    if ImGui.IsItemDeactivated(ctx) and drag and drag.id == b.id then
      local d = drag
      if d.eye then
        if eye and mx <= x + tw and my <= y + th then later(function() BBK.show(b.id, not p.on) end) end
      elseif inside then later(function() BBK.move(b.id, cx, cy) end) end
      drag = nil
    end
    if not (drag and drag.id == b.id and not drag.eye) then tile(b, p, x, y) end
  end
  if drag and not drag.eye then
    local t = inside and BBK.at(P, cx, cy)
    if t and t ~= drag.id then
      local x, y = x0 + (cx - 1) * (tw + g), y0 + (cy - 1) * (th + g)
      ImGui.DrawList_AddRect(dl, x, y, x + tw, y + th, acc, 6 * s, 0, 2)
    end
    tile(BBK.BY[drag.id], P[drag.id], mx - drag.dx, my - drag.dy, true)
  end
  ImGui.SetCursorScreenPos(ctx, x0, y0 + ny * (th + g))
  ImGui.Dummy(ctx, nx * (tw + g) - g, 1)
end

---------------------------------------------------------------- loop
local dock_w = nil
local function frame()
  local c = BB.tick("main")
  poll_pick()
  local pct, cw = BBK.fit(scale_pct(), SIZES, is_docked and dock_w or nil)
  local s, F = pct / 100, FONTS[pct]
  local acc = BBD.accent()

  ImGui.PushFont(ctx, F.n)
  ImGui.PushStyleColor(ctx, ImGui.Col_WindowBg, C.bg)
  ImGui.PushStyleColor(ctx, ImGui.Col_PopupBg, C.panel)
  ImGui.PushStyleColor(ctx, ImGui.Col_Button, C.cell)
  ImGui.PushStyleColor(ctx, ImGui.Col_ButtonHovered, BBD.lighten(C.cell, 16))
  ImGui.PushStyleColor(ctx, ImGui.Col_ButtonActive, BBD.lighten(C.cell, 28))
  ImGui.PushStyleColor(ctx, ImGui.Col_FrameBg, C.cell)
  ImGui.PushStyleColor(ctx, ImGui.Col_Header, BBD.alpha(acc, 0.35))
  ImGui.PushStyleColor(ctx, ImGui.Col_HeaderHovered, BBD.alpha(acc, 0.55))
  ImGui.PushStyleColor(ctx, ImGui.Col_CheckMark, acc)
  ImGui.PushStyleColor(ctx, ImGui.Col_Text, C.text)
  ImGui.PushStyleColor(ctx, ImGui.Col_TitleBgActive, C.panel)
  ImGui.PushStyleColor(ctx, ImGui.Col_TitleBg, C.bg)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 10 * s, 8 * s)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_FrameRounding, 4 * s)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_PopupRounding, 4)

  if dock_next ~= nil then ImGui.SetNextWindowDockID(ctx, dock_next) dock_next = nil end
  local flags = ImGui.WindowFlags_NoScrollbar | ImGui.WindowFlags_NoScrollWithMouse
    | ImGui.WindowFlags_NoCollapse | ImGui.WindowFlags_AlwaysAutoResize
  local visible, open = ImGui.Begin(ctx, "Board Buddy###BoardBuddy", true, flags)
  if visible then
    local d = ImGui.IsWindowDocked(ctx)
    if d ~= is_docked then
      is_docked = d
      r.SetExtState(DOCK_SEC, DOCK_KEY, d and tostring(ImGui.GetWindowDockID(ctx)) or "0", true)
    end
    dock_w = d and ImGui.GetWindowWidth(ctx) or nil
    local width = math.max(BBK.width(cw), 400) * s
    if d then width = math.min(width, math.max(dock_w - 20 * s, 200 * s)) end
    header(c, F, s, width)
    ImGui.Dummy(ctx, 1, 2 * s)
    if arrange then arrange_view(F, s) else drag = nil board(c, F, s, cw) end
    if want_menu then ImGui.OpenPopup(ctx, "slotmenu") want_menu = false end
    if menu_slot then slot_menu(c) end
    meter_menu(c)
    input_popup()
    settings_popup()
    blocks_popup()
    board_popup(c)
    ImGui.End(ctx)
  end
  ImGui.PopStyleVar(ctx, 3)
  ImGui.PopStyleColor(ctx, 12)
  ImGui.PopFont(ctx)
  return open
end

local function loop()
  if BB.rt("quit_main") == "1" then return end
  local open = frame()
  if post then local fn = post; post = nil; fn() end
  if open then r.defer(loop) end
end

r.atexit(function()
  BB.rt_del("alive_main")
  if picking and r.PromptForAction then r.PromptForAction(-1, 0, 0) end
  set_self_toggle(false)
end)

init_ctx()
r.defer(loop)
