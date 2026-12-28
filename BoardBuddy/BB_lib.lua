-- @noindex
-- ReNo Mellow - Board Buddy : shared library (data, context, slot actions).
-- A "board" = 2 pages (A, B) x 16 knobs + 8 switches, and a row of meters common to both pages
-- (board.M, see BB_meters.lua).
--   Track board  : saved in the track (P_EXT, saved with the project), follows the last touched track.
--   Global board : saved in REAPER's settings (all projects), used when no track is touched
--                  or when the board is switched to Global.
-- Slot types:
--   knob   { t = "p",   fx = FX GUID, p = param index, lab = label }      FX parameter
--          { t = "act2", up = command, dn = command, lab = label }        global: action right / left
--   switch { t = "p",   fx, p, m = "toggle" | "cycle" | "mom", lab }       FX parameter
--          { t = "byp", fx, lab }                                         FX bypass
--          { t = "act", cmd = command, lab }                              REAPER action
-- The slot actions (Knob 01-16, Switch 01-08) only work while the Board Buddy window
-- or its Display is open (heartbeat written every frame, not saved).

local r = reaper
BB = BB or {}
BB.VERSION = "1.3"
BB.S = "ReNoMellow_BoardBuddy"
BB.RT = "ReNoMellow_BoardBuddy_RT"
BB.ROOT = debug.getinfo(1, "S").source:match("^@(.*[/\\])") or ""
BB.P_EXT = "P_EXT:ReNoBoardBuddy"
BB.NK, BB.NS = 16, 8
-- where Board Buddy is installed, for other scripts (Strip Buddy loads saved boards through this library)
if r.GetExtState("ReNoMellow_BoardBuddy", "root") ~= BB.ROOT then
  r.SetExtState("ReNoMellow_BoardBuddy", "root", BB.ROOT, true)
end
BB.FILES = {
  main = "ReNo Mellow - Board Buddy.lua",
  display = "ReNo Mellow - Board Buddy - Display.lua",
}

---------------------------------------------------------------- settings
function BB.get(k, d)
  local v = r.GetExtState(BB.S, k)
  if v == "" then return d end
  return v
end
function BB.set(k, v) r.SetExtState(BB.S, k, tostring(v), true) end
function BB.flag(k, d) return tonumber(BB.get(k, d and 1 or 0)) == 1 end
function BB.set_flag(k, on) BB.set(k, on and 1 or 0) end
function BB.rt(k) local v = r.GetExtState(BB.RT, k) if v == "" then return nil end return v end
function BB.rt_set(k, v) r.SetExtState(BB.RT, k, tostring(v), false) end
function BB.rt_del(k) r.DeleteExtState(BB.RT, k, false) end
function BB.clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end

---------------------------------------------------------------- serialisation
local function ser(v)
  local t = type(v)
  if t == "number" then return string.format("%.17g", v)
  elseif t == "boolean" then return tostring(v)
  elseif t == "string" then return (string.format("%q", v):gsub("\\\n", "\\n"))
  elseif t == "table" then
    local out = {}
    for k, x in pairs(v) do
      local key = type(k) == "number" and ("[" .. k .. "]") or ("[" .. string.format("%q", k) .. "]")
      out[#out + 1] = key .. "=" .. ser(x)
    end
    return "{" .. table.concat(out, ",") .. "}"
  end
  return "nil"
end
BB.ser = ser

function BB.unser(s)
  if not s or s == "" then return nil end
  local f = load("return " .. s, "board", "t", {})
  if not f then return nil end
  local ok, v = pcall(f)
  if ok and type(v) == "table" then return v end
  return nil
end

function BB.new_board()
  return { A = { k = {}, s = {} }, B = { k = {}, s = {} }, M = {} }
end

local function fix(b)
  if type(b) ~= "table" then return BB.new_board() end
  for _, pg in ipairs({ "A", "B" }) do
    if type(b[pg]) ~= "table" then b[pg] = {} end
    if type(b[pg].k) ~= "table" then b[pg].k = {} end
    if type(b[pg].s) ~= "table" then b[pg].s = {} end
  end
  if type(b.M) ~= "table" then b.M = {} end
  return b
end

-- small cache: the windows read the board every frame
local cache = {}
local function cached(key, s)
  local c = cache[key]
  if c and c.s == s then return c.b end
  local b = fix(BB.unser(s))
  cache[key] = { s = s, b = b }
  return b
end

function BB.load_track(tr)
  if not tr then return BB.new_board() end
  local _, s = r.GetSetMediaTrackInfo_String(tr, BB.P_EXT, "", false)
  return cached(r.GetTrackGUID(tr), s)
end

function BB.save_track(tr, b)
  if not tr then return end
  r.GetSetMediaTrackInfo_String(tr, BB.P_EXT, ser(b), true)
end

function BB.load_global() return cached("global", r.GetExtState(BB.S, "global")) end
function BB.save_global(b) r.SetExtState(BB.S, "global", ser(b), true) end

function BB.save(c)
  if c.glob then BB.save_global(c.board) else BB.save_track(c.tr, c.board) end
end

---------------------------------------------------------------- context
-- c = { tr, glob, page, board, forced }
function BB.context()
  local tr = r.GetLastTouchedTrack()
  if tr and not r.ValidatePtr2(0, tr, "MediaTrack*") then tr = nil end
  local forced = BB.get("force_global", "0") == "1"
  local glob = forced or tr == nil
  local page = BB.get(glob and "page_g" or "page_t", "A")
  if page ~= "B" then page = "A" end
  local c = { glob = glob, page = page, forced = forced }
  if glob then c.board = BB.load_global() else c.tr = tr; c.board = BB.load_track(tr) end
  -- track whose FX the board drives: the track, or the master (master FX + monitoring FX) for the global board
  c.ftr = glob and r.GetMasterTrack(0) or tr
  return c
end

function BB.track_name(tr)
  if not tr then return "GLOBAL" end
  if tr == r.GetMasterTrack(0) then return "MASTER" end
  local _, name = r.GetTrackName(tr)
  local num = math.floor(r.GetMediaTrackInfo_Value(tr, "IP_TRACKNUMBER"))
  if name == "" then name = "Track " .. num end
  return name
end

function BB.track_color(tr)
  if not tr then return nil end
  local c = r.GetTrackColor(tr)
  if c == 0 then return nil end
  local rr, g, b = r.ColorFromNative(c)
  return (rr << 24) | (g << 16) | (b << 8) | 0xFF
end

function BB.toggle_page()
  local c = BB.context()
  BB.set(c.glob and "page_g" or "page_t", c.page == "A" and "B" or "A")
end

function BB.toggle_global()
  BB.set("force_global", BB.get("force_global", "0") == "1" and "0" or "1")
end

-- the A/B button follows the "A/B button mode" option
function BB.ab_mode() return BB.get("ab_mode", "pages") end
function BB.ab_button()
  if BB.ab_mode() == "tg" then BB.toggle_global() else BB.toggle_page() end
end
function BB.ab_other()
  if BB.ab_mode() == "tg" then BB.toggle_page() else BB.toggle_global() end
end

---------------------------------------------------------------- heartbeat
function BB.alive(role)
  local t = tonumber(BB.rt("alive_" .. role))
  return t ~= nil and r.time_precise() - t < 1.0
end
function BB.active() return BB.alive("main") or BB.alive("display") end

-- called every frame by the window and the Display
function BB.tick(role)
  BB.rt_set("alive_" .. role, r.time_precise())
  local c = BB.context()
  local key = (c.glob and "G" or r.GetTrackGUID(c.tr)) .. c.page
  if BB.rt("ctx_key") ~= key then
    BB.rt_set("ctx_key", key)
    BB.reset_pickup()
  end
  BB.web_tick(c)
  return c
end

---------------------------------------------------------------- commands
function BB.cmd_id(s)
  if not s or s == "" then return 0 end
  local n = tonumber(s)
  if n then return math.floor(n) end
  if s:sub(1, 1) ~= "_" then s = "_" .. s end
  return r.NamedCommandLookup(s) or 0
end

function BB.cmd_name(id)
  local n = r.ReverseNamedCommandLookup(id)
  if n and n ~= "" then return "_" .. n end
  return tostring(id)
end

function BB.cmd_text(s)
  local id = BB.cmd_id(s)
  if id <= 0 then return "(action not found)" end
  local t
  if r.CF_GetCommandText then t = r.CF_GetCommandText(0, id) end
  if (not t or t == "") and r.kbd_getTextFromCmd then
    local ok, v = pcall(r.kbd_getTextFromCmd, id, 0)
    if ok then t = v end
  end
  if not t or t == "" then t = tostring(s) end
  return t
end

function BB.register_self(key)
  local _, _, sec, cmd = r.get_action_context()
  if sec == 0 and cmd and cmd > 0 then
    local id = BB.cmd_name(cmd)
    if r.GetExtState(BB.S, key) ~= id then BB.set(key, id) end
  end
end

function BB.launch(which)
  local path = BB.ROOT .. BB.FILES[which]
  local cmd = BB.cmd_id(BB.get("cmd_" .. which, ""))
  if cmd == 0 and r.file_exists(path) then
    cmd = r.AddRemoveReaScript(true, 0, path, true) or 0
    if cmd > 0 then BB.set("cmd_" .. which, BB.cmd_name(cmd)) end
  end
  if cmd > 0 then r.Main_OnCommand(cmd, 0)
  else r.MB("Could not find:\n" .. path, "Board Buddy", 0) end
end

function BB.ensure_startup_hook()
  local sp = r.GetResourcePath() .. "/Scripts/__startup.lua"
  local target = BB.ROOT .. "BB_startup.lua"
  local block = "-- >>> ReNo Mellow Board Buddy (reopens the Display)\n"
    .. "do local f = [[" .. target .. "]]; if reaper.file_exists(f) then dofile(f) end end\n"
    .. "-- <<< ReNo Mellow Board Buddy\n"
  local cur = ""
  local fh = io.open(sp, "r")
  if fh then cur = fh:read("a") or "" fh:close() end
  if cur:find(block, 1, true) then return end
  local a, b = cur:find("%-%- >>> ReNo Mellow Board Buddy.-%-%- <<< ReNo Mellow Board Buddy\n?")
  if a then
    cur = cur:sub(1, a - 1) .. block .. cur:sub(b + 1)
  else
    if cur ~= "" and not cur:match("\n$") then cur = cur .. "\n" end
    cur = cur .. block
  end
  fh = io.open(sp, "w")
  if fh then fh:write(cur) fh:close() end
end

---------------------------------------------------------------- FX helpers
function BB.find_fx(tr, guid)
  if not tr or not guid then return nil end
  for i = 0, r.TrackFX_GetCount(tr) - 1 do
    if r.TrackFX_GetFXGUID(tr, i) == guid then return i end
  end
  for i = 0, r.TrackFX_GetRecCount(tr) - 1 do
    local idx = 0x1000000 + i
    if r.TrackFX_GetFXGUID(tr, idx) == guid then return idx end
  end
  return nil
end

-- FX of a slot: by GUID, else by full name (+ occurrence), e.g. master FX of another project
function BB.slot_fx(tr, sl)
  if not tr or not sl or not sl.fx then return nil end
  local fx = BB.find_fx(tr, sl.fx)
  if fx or not sl.fxf then return fx end
  local cnt = 0
  for _, f in ipairs(BB.list_fx(tr)) do
    if BB.fx_full(tr, f) == sl.fxf then
      cnt = cnt + 1
      if cnt == (sl.occ or 1) then return f end
    end
  end
  return nil
end

-- " (monitoring)" for the monitoring FX of the master, " (input FX)" for a track's input FX
function BB.chain_suffix(tr, fx)
  if fx < 0x1000000 then return "" end
  return tr == r.GetMasterTrack(0) and " (monitoring)" or " (input FX)"
end

function BB.fx_full(tr, fx)
  local _, n = r.TrackFX_GetFXName(tr, fx)
  return n or ""
end

function BB.fx_short(tr, fx)
  local ok, ren = r.TrackFX_GetNamedConfigParm(tr, fx, "renamed_name")
  if ok and ren and ren ~= "" then return ren end
  local n = BB.fx_full(tr, fx)
  n = n:gsub("^%w+i?:%s*", "")           -- "JS: ", "VST3: ", "CLAPi: "
  n = n:gsub("%s*%b()%s*$", "")           -- " (vendor)"
  n = n:match("([^/\\]+)$") or n          -- JS path
  return n
end

function BB.param_name(tr, fx, p)
  local _, n = r.TrackFX_GetParamName(tr, fx, p)
  return n or ("Param " .. (p + 1))
end

function BB.list_fx(tr)
  local out = {}
  if not tr then return out end
  for i = 0, r.TrackFX_GetCount(tr) - 1 do out[#out + 1] = i end
  for i = 0, r.TrackFX_GetRecCount(tr) - 1 do out[#out + 1] = 0x1000000 + i end
  return out
end

-- last touched FX parameter, only if it is on track tr: returns fx, param or nil + message
function BB.last_touched(tr)
  local ok, tnum, fxnum, pnum = r.GetLastTouchedFX()
  if not ok then return nil, "Touch a plug-in parameter first." end
  if ((fxnum >> 16) & 0xFFFF) ~= 0 then return nil, "Item FX are not supported." end
  local ltr = tnum == 0 and r.GetMasterTrack(0) or r.GetTrack(0, tnum - 1)
  if ltr ~= tr then return nil, "The last touched parameter is on another track." end
  local fx = fxnum & 0xFFFF
  if (fxnum & 0x1000000) ~= 0 then fx = 0x1000000 + fx end
  return fx, pnum
end

-- switch mode for a parameter: toggle for 2-state params, cycle for stepped ones
function BB.auto_mode(tr, fx, p)
  local ok, step, _, _, istoggle = r.TrackFX_GetParameterStepSizes(tr, fx, p)
  if ok and istoggle then return "toggle" end
  if ok and step and step > 0 then
    local _, mn, mx = r.TrackFX_GetParam(tr, fx, p)
    if mx > mn and (mx - mn) / step > 1.5 then return "cycle" end
  end
  return "toggle"
end

function BB.fx_occ(tr, fx)
  local name, occ = BB.fx_full(tr, fx), 0
  for _, f in ipairs(BB.list_fx(tr)) do
    if BB.fx_full(tr, f) == name then occ = occ + 1 end
    if f == fx then break end
  end
  return occ
end

function BB.make_param_slot(tr, fx, p, kind)
  local sl = { t = "p", fx = r.TrackFX_GetFXGUID(tr, fx), p = p, lab = BB.param_name(tr, fx, p),
               fxn = BB.fx_short(tr, fx), fxi = fx, fxf = BB.fx_full(tr, fx), occ = BB.fx_occ(tr, fx) }
  if kind == "S" then sl.m = BB.auto_mode(tr, fx, p) end
  return sl
end

function BB.make_bypass_slot(tr, fx)
  local n = BB.fx_short(tr, fx)
  return { t = "byp", fx = r.TrackFX_GetFXGUID(tr, fx), lab = n, fxn = n, fxi = fx, fxf = BB.fx_full(tr, fx),
           occ = BB.fx_occ(tr, fx) }
end

---------------------------------------------------------------- slots
function BB.page(c) return c.board[c.page] end
function BB.slot(c, kind, n)
  if kind == "M" then return c.board.M[n] end
  local pg = BB.page(c)
  return (kind == "K" and pg.k or pg.s)[n]
end
function BB.set_slot(c, kind, n, sl)
  if kind == "M" then c.board.M[n] = sl return end
  local pg = BB.page(c)
  ;(kind == "K" and pg.k or pg.s)[n] = sl
end

function BB.slot_name(kind, n) return string.format("%s%02d", kind, n) end

-- everything the windows need to draw a slot
function BB.info(c, kind, n)
  local sl = BB.slot(c, kind, n)
  local I = { sl = sl, kind = kind, n = n }
  if not sl then I.empty = true return I end
  I.lab = sl.lab or ""
  if sl.t == "p" or sl.t == "byp" then
    I.fxn = sl.fxn or ""
    local fx = BB.slot_fx(c.ftr, sl)
    if not fx then I.missing = true; I.txt = "FX not found" return I end
    I.fx = fx
    I.fxn = BB.fx_short(c.ftr, fx)
    if sl.t == "p" then
      I.v = r.TrackFX_GetParamNormalized(c.ftr, fx, sl.p)
      local _, txt = r.TrackFX_GetFormattedParamValue(c.ftr, fx, sl.p)
      I.txt = txt or ""
      I.on = I.v >= 0.5
    else
      I.on = r.TrackFX_GetEnabled(c.ftr, fx)
      I.txt = I.on and "ON" or "BYPASSED"
    end
  elseif sl.t == "act" then
    local id = BB.cmd_id(sl.cmd)
    I.fxn = "ACTION"
    I.on = id > 0 and r.GetToggleCommandState(id) == 1
    I.missing = id <= 0
    I.txt = id > 0 and "" or "action not found"
  elseif sl.t == "act2" then
    I.fxn = "ACTIONS"
    I.txt = "<  >"
  end
  return I
end

---------------------------------------------------------------- pickup (soft takeover)
function BB.reset_pickup(kind, n)
  if kind then
    BB.rt_del("pk_" .. kind .. n)
    BB.rt_del("pv_" .. kind .. n)
    return
  end
  for i = 1, BB.NK do BB.rt_del("pk_K" .. i) BB.rt_del("pv_K" .. i) end
end

local function pickup_ok(n, v, cur)
  if not BB.flag("pickup", true) then return true end
  if BB.rt("pk_K" .. n) == "1" then BB.rt_set("pv_K" .. n, v) return true end
  local last = tonumber(BB.rt("pv_K" .. n))
  BB.rt_set("pv_K" .. n, v)
  local near = math.abs(v - cur) < 0.03
  local crossed = last ~= nil and (last - cur) * (v - cur) <= 0
  if near or crossed then BB.rt_set("pk_K" .. n, "1") BB.rt_del("waiting") return true end
  BB.rt_set("waiting", "K" .. n)
  return false
end

---------------------------------------------------------------- applying a value
local BASE_STEP = { fine = 0.005, normal = 0.01, coarse = 0.025 }
function BB.base_step() return BASE_STEP[BB.get("enc_step", "normal")] or 0.01 end

function BB.norm_step(tr, fx, p)
  local base = BB.base_step()
  local ok, step = r.TrackFX_GetParameterStepSizes(tr, fx, p)
  if ok and step and step > 0 then
    local _, mn, mx = r.TrackFX_GetParam(tr, fx, p)
    if mx > mn then
      local s = step / (mx - mn)
      if s > base then return s end
    end
  end
  return base
end

function BB.note_last(kind, n)
  BB.rt_set("last", kind .. n)
  BB.rt_set("last_t", r.time_precise())
end

function BB.last()
  local s = BB.rt("last")
  if not s then return nil end
  local kind, n = s:match("^(%a)(%d+)$")
  return kind, tonumber(n)
end

-- inp: knob   { abs = 0..1 } (absolute MIDI) | { d = steps } (relative, wheel) | { dn = normalized delta } (drag)
--      switch { press = true | false }
function BB.apply(c, kind, n, inp)
  local sl = BB.slot(c, kind, n)
  if not sl then return false end
  BB.note_last(kind, n)

  if kind == "K" then
    if sl.t == "act2" then
      local d = inp.d or inp.dn
      if inp.abs then
        local key = "pv_K" .. n
        local last = tonumber(BB.rt(key))
        BB.rt_set(key, inp.abs)
        if not last then return false end
        d = inp.abs - last
      end
      if not d or d == 0 then return false end
      local id = BB.cmd_id(d > 0 and sl.up or sl.dn)
      if id > 0 then r.Main_OnCommand(id, 0) end
      return true
    end
    if sl.t ~= "p" then return false end
    local fx = BB.slot_fx(c.ftr, sl)
    if not fx then return false end
    local tr, p = c.ftr, sl.p
    local cur = r.TrackFX_GetParamNormalized(tr, fx, p)
    local new
    if inp.abs then
      if not pickup_ok(n, inp.abs, cur) then return false end
      new = inp.abs
    elseif inp.set then
      new = inp.set
      BB.rt_del("pk_K" .. n)          -- moved from the web page: the hardware has to pick up again
    elseif inp.dn then
      new = cur + inp.dn
      BB.rt_del("pk_K" .. n)          -- moved on screen: the hardware has to pick up again
    else
      new = cur + (inp.d or 0) * BB.norm_step(tr, fx, p)
    end
    r.TrackFX_SetParamNormalized(tr, fx, p, BB.clamp(new, 0, 1))
    return true
  end

  -- switches
  local press = inp.press ~= false
  if sl.t == "act" then
    if press then
      local id = BB.cmd_id(sl.cmd)
      if id > 0 then r.Main_OnCommand(id, 0) end
    end
    return true
  end
  local fx = BB.slot_fx(c.ftr, sl)
  if not fx then return false end
  local tr = c.ftr
  if sl.t == "byp" then
    if press then r.TrackFX_SetEnabled(tr, fx, not r.TrackFX_GetEnabled(tr, fx)) end
    return true
  end
  local p, m = sl.p, sl.m or "toggle"
  if m == "mom" then
    r.TrackFX_SetParamNormalized(tr, fx, p, press and 1 or 0)
    return true
  end
  if not press then return false end
  if m == "cycle" then
    local ok, step = r.TrackFX_GetParameterStepSizes(tr, fx, p)
    local val, mn, mx = r.TrackFX_GetParam(tr, fx, p)
    if ok and step and step > 0 then
      local nv = val + step
      if nv > mx + step * 0.01 then nv = mn end
      r.TrackFX_SetParam(tr, fx, p, nv)
      return true
    end
  end
  local cur = r.TrackFX_GetParamNormalized(tr, fx, p)
  r.TrackFX_SetParamNormalized(tr, fx, p, cur >= 0.5 and 0 or 1)
  return true
end

-- typed value (real value of the parameter, e.g. "-12" for a gain in dB)
function BB.type_value(c, n, s)
  local sl = BB.slot(c, "K", n)
  if not sl or sl.t ~= "p" then return end
  local fx = BB.slot_fx(c.ftr, sl)
  local v = tonumber((s or ""):match("[-+]?%d*%.?%d+"))
  if not fx or not v then return end
  local _, mn, mx = r.TrackFX_GetParam(c.ftr, fx, sl.p)
  r.TrackFX_SetParam(c.ftr, fx, sl.p, BB.clamp(v, mn, mx))
  BB.reset_pickup("K", n)
end

---------------------------------------------------------------- copy / paste a board
-- FX are found again by name (same occurrence), then by position, on the target track
local function remap_fx(tr, sl)
  if not sl.fx then return sl end
  local cnt, want = 0, nil
  if sl.fxf and sl.occ then
    for _, fx in ipairs(BB.list_fx(tr)) do
      if BB.fx_full(tr, fx) == sl.fxf then
        cnt = cnt + 1
        if cnt == sl.occ then want = fx break end
      end
    end
  end
  if not want and sl.fxi then
    local g = r.TrackFX_GetFXGUID(tr, sl.fxi)
    if g then want = sl.fxi end
  end
  local out = {}
  for k, v in pairs(sl) do out[k] = v end
  if want then out.fx = r.TrackFX_GetFXGUID(tr, want); out.fxi = want end
  return out
end

-- copy of the board where every FX slot also keeps the FX position, full name and
-- occurrence (n-th FX with that name): used to find the FX again on another track / project
function BB.annotate(c)
  local b = BB.unser(ser(c.board)) or BB.new_board()
  local tr = c.ftr
  for _, list in ipairs({ b.A.k, b.A.s, b.B.k, b.B.s, b.M or {} }) do
    for _, sl in pairs(list) do
      if sl.fx then
        local fx = BB.slot_fx(tr, sl)
        if fx then sl.fxi, sl.fxf, sl.occ = fx, BB.fx_full(tr, fx), BB.fx_occ(tr, fx) end
      end
    end
  end
  return b
end

function BB.copy_board(c)
  BB.set("clip", ser(BB.annotate(c)))
  BB.set("clip_kind", c.glob and "global" or "track")
end

function BB.has_clip() return BB.get("clip", "") ~= "" end

-- board b (annotated) put on track tr, its FX found again on that track
function BB.remap_board(tr, b)
  local nb = BB.new_board()
  for _, pg in ipairs({ "A", "B" }) do
    for i, sl in pairs(b[pg].k) do nb[pg].k[i] = remap_fx(tr, sl) end
    for i, sl in pairs(b[pg].s) do nb[pg].s[i] = remap_fx(tr, sl) end
  end
  for i, sl in pairs(b.M or {}) do nb.M[i] = remap_fx(tr, sl) end
  return nb
end

-- the tracks a paste / load goes to: the board shown + the other selected tracks
function BB.targets(c)
  local targets = { c.tr }
  for i = 0, r.CountSelectedTracks(0) - 1 do
    local t = r.GetSelectedTrack(0, i)
    if t ~= c.tr then targets[#targets + 1] = t end
  end
  return targets
end

-- pastes on the board shown, and on the other selected tracks when it is a track board
function BB.paste_board(c)
  local b = BB.unser(BB.get("clip", ""))
  if not b then return end
  b = fix(b)
  r.Undo_BeginBlock()
  if c.glob then
    BB.save_global(BB.remap_board(c.ftr, b))
  else
    for _, tr in ipairs(BB.targets(c)) do BB.save_track(tr, BB.remap_board(tr, b)) end
  end
  r.Undo_EndBlock("Board Buddy: paste board", -1)
end

---------------------------------------------------------------- web control (BoardBuddy.html)
-- The board shown is published as JSON in ExtState WEB/snap (10 times a second, while the window
-- or the Display is open); the page sends its commands through WEB/cmd = seq|op|arg1|arg2
-- (percent-encoded parts) and waits for WEB/ack = seq.
BB.WEB = "ReNoMellow_BoardBuddy_WEB"

local function jstr(v)
  v = tostring(v or "")
  v = v:gsub('[%c"\\]', function(ch)
    if ch == '"' then return '\\"'
    elseif ch == "\\" then return "\\\\"
    elseif ch == "\n" then return "\\n"
    elseif ch == "\r" then return "\\r"
    elseif ch == "\t" then return "\\t" end
    return string.format("\\u%04x", ch:byte())
  end)
  return '"' .. v .. '"'
end

local function hex(col)
  if not col then return "" end
  return string.format("#%06x", (col >> 8) & 0xFFFFFF)
end

local function slot_json(c, kind, n)
  local I = BB.info(c, kind, n)
  if I.empty then return '{"e":true}' end
  local t = { '"lab":' .. jstr(I.lab), '"fxn":' .. jstr(I.fxn), '"txt":' .. jstr(I.txt) }
  if I.missing then t[#t + 1] = '"m":true' end
  if I.v then t[#t + 1] = '"v":' .. string.format("%.4f", I.v) end
  if I.on then t[#t + 1] = '"on":true' end
  if I.sl and I.sl.t == "act2" then t[#t + 1] = '"act2":true' end
  if kind == "S" and I.sl and I.sl.t == "p" and I.sl.m == "mom" then t[#t + 1] = '"mom":true' end
  return "{" .. table.concat(t, ",") .. "}"
end

function BB.web_snapshot(c)
  local k, sw = {}, {}
  for i = 1, BB.NK do k[i] = slot_json(c, "K", i) end
  for i = 1, BB.NS do sw[i] = slot_json(c, "S", i) end
  local lk, ln = BB.last()
  local acc = ({ green = "#3fcf9a", orange = "#f0912e" })[BB.get("color", "green")] or "#3fcf9a"
  return "{" .. table.concat({
    '"name":' .. jstr(c.glob and "GLOBAL BOARD" or BB.track_name(c.tr)),
    '"col":' .. jstr(hex(BB.track_color(c.tr))),
    '"glob":' .. (c.glob and "true" or "false"),
    '"page":' .. jstr(c.page),
    '"acc":' .. jstr(acc),
    '"last":' .. jstr(lk and (lk .. ln) or ""),
    '"k":[' .. table.concat(k, ",") .. "]",
    '"s":[' .. table.concat(sw, ",") .. "]",
  }, ",") .. "}"
end

local function unesc(v)
  return (v:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

function BB.web_tick(c)
  local now = r.time_precise()
  -- commands
  local cmd = r.GetExtState(BB.WEB, "cmd")
  if cmd ~= "" and cmd ~= BB.rt("web_last") then
    BB.rt_set("web_last", cmd)
    local p = {}
    for part in (cmd .. "|"):gmatch("([^|]*)|") do p[#p + 1] = unesc(part) end
    local op, a1, a2 = p[2], tonumber(p[3]), tonumber(p[4])
    if op == "page" then BB.toggle_page()
    elseif op == "tg" then BB.toggle_global()
    elseif op == "k_set" and a1 and a2 then BB.apply(c, "K", a1, { set = BB.clamp(a2, 0, 1) })
    elseif op == "k_d" and a1 and a2 then BB.apply(c, "K", a1, { d = a2 })
    elseif op == "s_down" and a1 then BB.apply(c, "S", a1, { press = true })
    elseif op == "s_up" and a1 then BB.apply(c, "S", a1, { press = false })
    elseif op == "sel" and p[3] then
      local kind, n = p[3]:match("^(%a)(%d+)$")
      if kind then BB.note_last(kind, tonumber(n)) end
    end
    r.SetExtState(BB.WEB, "ack", p[1] or "", false)
    BB.rt_set("web_t", 0)                                   -- republish right away
  end
  -- snapshot + heartbeat
  local last = tonumber(BB.rt("web_t")) or 0
  if now - last >= 0.1 then
    BB.rt_set("web_t", now)
    r.SetExtState(BB.WEB, "hb", string.format("%.2f", now), false)
    local snap = BB.web_snapshot(BB.context())
    if snap ~= r.GetExtState(BB.WEB, "snap") then r.SetExtState(BB.WEB, "snap", snap, false) end
  end
end

---------------------------------------------------------------- saved boards (between projects)
-- one file per board in Data/ReNo_BoardBuddy/boards/<name>.bbboard
-- first line: "-- Board Buddy board; chain=0|1; kind=track|global", then "return { ... }"
BB.LIB = r.GetResourcePath() .. "/Data/ReNo_BoardBuddy/boards/"

function BB.safe_name(n)
  n = (n or ""):gsub('[\\/:%*%?"<>|]', "_"):gsub("^%s+", ""):gsub("%s+$", "")
  return n
end

function BB.lib_path(name) return BB.LIB .. BB.safe_name(name) .. ".bbboard" end

function BB.list_saved()
  local out, i = {}, 0
  while true do
    local f = r.EnumerateFiles(BB.LIB, i)
    if not f then break end
    i = i + 1
    if f:match("%.bbboard$") then
      local e = { file = BB.LIB .. f, name = f:gsub("%.bbboard$", "") }
      local fh = io.open(e.file, "r")
      if fh then
        local first = fh:read("l") or ""
        fh:close()
        e.chain = first:match("chain=1") ~= nil
        e.kind = first:match("kind=(%a+)") or "track"
      end
      out[#out + 1] = e
    end
  end
  table.sort(out, function(a, b) return a.name:lower() < b.name:lower() end)
  return out
end

-- track chunk: lines + first / last line of the main FX chain block ("<FXCHAIN", not "<FXCHAIN_REC")
local function chunk_lines(tr)
  local _, chunk = r.GetTrackStateChunk(tr, "", false)
  local lines = {}
  for l in (chunk .. "\n"):gmatch("(.-)\r?\n") do lines[#lines + 1] = l end
  local k
  for i, l in ipairs(lines) do
    local t = l:match("^%s*(.-)%s*$")
    if t == "<FXCHAIN" or t:match("^<FXCHAIN%s") then k = i break end
  end
  if not k then return lines end
  local depth = 0
  for j = k, #lines do
    local t = lines[j]:match("^%s*(.-)%s*$")
    if t:sub(1, 1) == "<" then depth = depth + 1 elseif t == ">" then depth = depth - 1 end
    if depth == 0 then return lines, k, j end
  end
  return lines
end

function BB.get_chain(tr)
  local lines, k, j = chunk_lines(tr)
  if not k then return nil end
  return table.concat(lines, "\n", k, j)
end

-- replaces the FX chain of tr (FXID lines removed so that REAPER gives the FX new GUIDs)
function BB.set_chain(tr, chain)
  local lines, k, j = chunk_lines(tr)
  local new = {}
  for l in (chain .. "\n"):gmatch("(.-)\r?\n") do
    if not l:match("^%s*FXID%s") then new[#new + 1] = l end
  end
  local out = {}
  if k then
    for i = 1, k - 1 do out[#out + 1] = lines[i] end
    for _, l in ipairs(new) do out[#out + 1] = l end
    for i = j + 1, #lines do out[#out + 1] = lines[i] end
  else
    local last = #lines
    while last > 0 and not lines[last]:match("^%s*>%s*$") do last = last - 1 end
    for i = 1, last - 1 do out[#out + 1] = lines[i] end
    for _, l in ipairs(new) do out[#out + 1] = l end
    for i = last, #lines do out[#out + 1] = lines[i] end
  end
  r.SetTrackStateChunk(tr, table.concat(out, "\n"), false)
end

function BB.save_lib(c, name, with_chain)
  r.RecursiveCreateDirectory(BB.LIB, 0)
  local chain = (with_chain and not c.glob) and BB.get_chain(c.tr) or nil
  local data = { name = name, kind = c.glob and "global" or "track", board = BB.annotate(c), chain = chain }
  local fh = io.open(BB.lib_path(name), "w")
  if not fh then return false end
  fh:write("-- Board Buddy board; chain=" .. (chain and 1 or 0) .. "; kind=" .. data.kind .. "\n")
  fh:write("return " .. ser(data) .. "\n")
  fh:close()
  return true
end

function BB.read_lib(file)
  local fh = io.open(file, "r")
  if not fh then return nil end
  local txt = fh:read("a")
  fh:close()
  local f = load(txt, "bbboard", "t", {})
  if not f then return nil end
  local ok, v = pcall(f)
  if ok and type(v) == "table" and type(v.board) == "table" then return v end
  return nil
end

-- puts saved board d (read_lib) on track tr: its FX chain (if saved) replaces the track's FX,
-- then the board finds its FX on the track. No undo block: the caller makes one.
function BB.put_saved(tr, d)
  if d.chain then BB.set_chain(tr, d.chain) end
  BB.save_track(tr, BB.remap_board(tr, fix(d.board)))
end

-- for other scripts (Strip Buddy): saved board by name on track tr; false if not found
function BB.put_saved_name(tr, name)
  local d = BB.read_lib(BB.lib_path(name))
  if not d then return false end
  BB.put_saved(tr, d)
  return true
end

-- loads a saved board on the board shown (+ the other selected tracks); a saved FX chain
-- replaces the FX chain of those tracks
function BB.load_lib(c, file)
  local d = BB.read_lib(file)
  if not d then return false end
  local b = fix(d.board)
  r.Undo_BeginBlock()
  r.PreventUIRefresh(1)
  if c.glob then
    BB.save_global(BB.remap_board(c.ftr, b))
  else
    for _, tr in ipairs(BB.targets(c)) do BB.put_saved(tr, d) end
  end
  r.PreventUIRefresh(-1)
  r.Undo_EndBlock("Board Buddy: load board " .. (d.name or ""), -1)
  return true
end

---------------------------------------------------------------- slot actions (MIDI / keyboard)
-- every action file only calls BB.run_slot(): what it does comes from its file name
function BB.run_slot(path)
  local _, _, sec, cmd, mode, res, val = r.get_action_context()
  r.defer(function() end) -- no undo point
  if cmd and cmd > 0 then r.SetToggleCommandState(sec, cmd, 0) end
  local name = (path:match("([^/\\]+)%.lua$") or ""):match("Board Buddy %- (.+)$")
  if not name then return end
  if not BB.active() then return end   -- window and Display closed: nothing happens

  if name == "Toggle page AB" then return BB.toggle_page() end
  if name == "Toggle Track Global" then return BB.toggle_global() end
  if name == "AB button" then return BB.ab_button() end

  local kind, n = name:match("^(%a+) (%d+)$")
  n = tonumber(n)
  if not n then return end
  local c = BB.context()
  local midi = mode ~= nil and mode >= 0 and val ~= nil and val >= 0
  if kind == "Knob" and n <= BB.NK then
    local inp
    if not midi then
      inp = { d = 1 }                                     -- keyboard: one step up
    elseif mode == 0 then
      inp = { abs = val / ((res and res > 0) and res or 127) }
    else
      local d = val
      if math.abs(d) >= 15 then d = d > 0 and 1 or -1 end -- mouse wheel
      if BB.flag("enc_rev", false) then d = -d end
      inp = { d = d }
    end
    BB.apply(c, "K", n, inp)
  elseif kind == "Switch" and n <= BB.NS then
    local press = true
    if midi and mode == 0 then press = val > 0 end        -- CC / note buttons: 127 = press, 0 = release
    BB.apply(c, "S", n, { press = press })
  end
end
