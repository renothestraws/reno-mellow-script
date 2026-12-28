-- @noindex
-- ReNo Mellow - Board Buddy : meter row (reading the plug-ins, drawing), shared by the window and the Display.
-- The row is kept in the board (board.M[1..8]) and is common to pages A and B. A meter takes w columns.
--   { t = "m", mk = "delta" | "probe" | "gr" | "tuner" | "trk", st = style, w = columns, fx..., lab }
-- Values come from:
--   RMdelta, RMprobe, RMguitartuner 1.1+ : shared memory "RMmeters" (layout in the header of each plug-in)
--   any plug-in reporting its gain reduction to REAPER (ReaComp...) : GainReduction_dB
--   track level : REAPER's own track meter
BBM = {}
local r = reaper
local pi = math.pi

BBM.N = 8
BBM.STYLES = {
  delta = { { "needle", "Needle" }, { "bar", "Bar" }, { "graph", "History" } },
  gr    = { { "bar", "Bar" }, { "needle", "Needle" }, { "graph", "History" } },
  probe = { { "spec", "Spectrum" }, { "vu", "VU meter" }, { "peak", "Peak" } },
}
local DEF_W = { needle = 2, bar = 1, graph = 2, spec = 4, vu = 2, peak = 1, tuner = 2 }
function BBM.def_width(mk, st) return DEF_W[st or mk] or 1 end

r.gmem_attach("RMmeters")
local gm = r.gmem_read

---------------------------------------------------------------- finding what can be shown
local function rm_kind(tr, fx)
  local ok, id = r.TrackFX_GetNamedConfigParm(tr, fx, "fx_ident")
  local s = ((ok and id) or "") .. " " .. BB.fx_full(tr, fx)
  if s:find("RMdelta", 1, true) then return "delta" end
  if s:find("RMprobe", 1, true) then return "probe" end
  if s:find("RMguitartuner", 1, true) then return "tuner" end
  return nil
end

local function param(tr, fx, i) return (r.TrackFX_GetParam(tr, fx, i)) or 0 end
local function iparam(tr, fx, i) return math.floor(param(tr, fx, i) + 0.5) end

-- everything the row can show for the board: { mk, st, fx, name, auto }
function BBM.sources(c)
  local out, tr = {}, c.ftr
  if not tr then return out end
  for _, fx in ipairs(BB.list_fx(tr)) do
    local k = rm_kind(tr, fx)
    local nm = BB.fx_short(tr, fx)
    if k then nm = nm:gsub("%s*%- ReNo Mellow.*$", "") end
    nm = nm .. BB.chain_suffix(tr, fx)
    if k == "delta" then
      if iparam(tr, fx, 0) == 1 then
        out[#out + 1] = { mk = "delta", st = "needle", fx = fx, name = nm .. "  -  pair " .. iparam(tr, fx, 1), auto = true }
      end
    elseif k == "probe" then
      local p = nm .. " " .. iparam(tr, fx, 0) .. "  -  "
      out[#out + 1] = { mk = "probe", st = "spec", fx = fx, name = p .. "spectrum", auto = true }
      out[#out + 1] = { mk = "probe", st = "vu", fx = fx, name = p .. "VU meter", auto = true }
      out[#out + 1] = { mk = "probe", st = "peak", fx = fx, name = p .. "peak" }
    elseif k == "tuner" then
      -- needs version 1.1 (tuner number = last parameter)
      out[#out + 1] = { mk = "tuner", fx = fx, name = nm, auto = true }
    else
      local ok, v = r.TrackFX_GetNamedConfigParm(tr, fx, "GainReduction_dB")
      if ok and tonumber(v) then
        out[#out + 1] = { mk = "gr", st = "bar", fx = fx, name = nm .. "  -  gain reduction", auto = true }
      end
    end
  end
  out[#out + 1] = { mk = "trk", st = "peak", name = c.glob and "Master level" or "Track level" }
  return out
end

function BBM.make(c, s)
  local sl = { t = "m", mk = s.mk, st = s.st, w = BBM.def_width(s.mk, s.st) }
  if s.fx then
    local tr, n = c.ftr, BB.fx_short(c.ftr, s.fx)
    sl.fx, sl.fxn, sl.fxi = r.TrackFX_GetFXGUID(tr, s.fx), n, s.fx
    sl.fxf, sl.occ = BB.fx_full(tr, s.fx), BB.fx_occ(tr, s.fx)
  end
  return sl
end

local function same(sl, s, guid) return sl and sl.mk == s.mk and sl.st == s.st and sl.fx == guid end

-- sources of the automatic list that the row does not show yet
function BBM.unused(c)
  local out = {}
  for _, s in ipairs(BBM.sources(c)) do
    if s.auto then
      local guid, used = r.TrackFX_GetFXGUID(c.ftr, s.fx), false
      for i = 1, BBM.N do
        local sl = c.board.M[i]
        if same(sl, s, guid) or (sl and sl.fx == guid and s.mk ~= "probe") then used = true end
      end
      if not used then out[#out + 1] = s end
    end
  end
  return out
end

-- cells of the row, left to right: { n, w, sl } ; a meter stops at the next one
-- mode (see BBK.meter_mode): "split" or "stack" = a meter also stops at the end of its block of 4,
-- except one of 8 columns in "stack" (both blocks)
function BBM.layout(M, mode)
  local out, i = {}, 1
  while i <= BBM.N do
    local sl, w = M[i], 1
    if sl then
      local want = BB.clamp(math.floor(tonumber(sl.w) or 1), 1, BBM.N - i + 1)
      while w < want and not M[i + w] do w = w + 1 end
      if mode and mode ~= "row" and not (mode == "stack" and i == 1 and w == BBM.N) then w = math.min(w, 4 - (i - 1) % 4) end
    end
    out[#out + 1] = { n = i, w = w, sl = sl }
    i = i + w
  end
  return out
end

function BBM.any(M) for i = 1, BBM.N do if M[i] then return true end end return false end

-- fills the free cells with what the track has; returns how many were added
-- shown(n) = is that cell visible
function BBM.auto_fill(c, mode, shown)
  local M, added = c.board.M, 0
  for _, s in ipairs(BBM.unused(c)) do
    local want, best, bw = BBM.def_width(s.mk, s.st), nil, 0
    local run = 0
    for _, cell in ipairs(BBM.layout(M, mode)) do
      if mode and mode ~= "row" and cell.n == 5 then run = 0 end
      if cell.sl or (shown and not shown(cell.n)) then run = 0 else
        run = run + 1
        local start, got = cell.n - run + 1, math.min(run, want)
        if got > bw then best, bw = start, got end
      end
    end
    if best then
      local sl = BBM.make(c, s)
      sl.w = bw
      M[best] = sl
      added = added + 1
    end
  end
  return added
end

---------------------------------------------------------------- reading
-- a plug-in is alive while its clock (first slot) keeps moving
local beats = {}
local function alive(idx)
  local v, now = gm(idx), r.time_precise()
  local b = beats[idx]
  if not b then beats[idx] = { v = v, t = -10 } return false end
  if v ~= b.v then b.v, b.t = v, now end
  return now - b.t < 0.6
end

local mem = {}          -- per meter: smoothing, history, peak hold
local function memory(key)
  local m = mem[key]
  if not m then m = { h = {}, hn = 0, ht = 0 } mem[key] = m end
  return m
end

local HN = 240          -- history: 240 steps of 25 ms = 6 s
local function push_history(m, v)
  if not m.ex or math.abs(v) > math.abs(m.ex) then m.ex = v end
  local now = r.time_precise()
  if now - m.ht > 1 then m.ht = now end
  while now - m.ht >= 0.025 do
    m.ht = m.ht + 0.025
    m.hn = m.hn % HN + 1
    m.h[m.hn] = m.ex or 0
    m.ex = nil
  end
end

-- live state of a meter: { ok, txt, ... } ; msg when there is nothing to show
function BBM.read(c, sl)
  local D = { mk = sl.mk, st = sl.st }
  if sl.mk == "trk" then
    D.lab = c.glob and "MASTER" or "TRACK"
    local m = memory("trk" .. tostring(c.ftr))
    D.pk, D.hold = {}, {}
    for ch = 0, 1 do
      local v = c.ftr and r.Track_GetPeakInfo(c.ftr, ch) or 0
      local db = v > 0.0000001 and 20 * math.log(v, 10) or -150
      local now = r.time_precise()
      local hk, tk = "p" .. ch, "t" .. ch
      if not m[hk] or db >= m[hk] or now - m[tk] > 2 then m[hk], m[tk] = db, now end
      D.pk[ch + 1], D.hold[ch + 1] = db, m[hk]
    end
    D.ok = true
    return D
  end
  local tr = c.ftr
  local fx = BB.slot_fx(tr, sl)
  D.lab = (sl.fxn or ""):gsub("%s*%- ReNo Mellow.*$", "")
  if not fx then D.missing = true D.msg = "FX not found" return D end
  D.fx = fx
  if not r.TrackFX_GetEnabled(tr, fx) and sl.mk ~= "gr" then D.msg = "bypassed" return D end
  if sl.mk == "gr" then
    D.lab = BB.fx_short(tr, fx)
    local ok, v = r.TrackFX_GetNamedConfigParm(tr, fx, "GainReduction_dB")
    v = ok and tonumber(v) or 0
    if not r.TrackFX_GetEnabled(tr, fx) then v = 0 D.off = true end
    local m = memory(sl.fx)
    v = BB.clamp(v, -60, 60)
    m.v = (m.v and v > m.v) and m.v + (v - m.v) * 0.35 or v       -- reduction shown at once, soft return
    if math.abs(m.v) < 0.02 then m.v = 0 end
    D.v, D.rng, D.ok, D.m = m.v, 20, true, m
    push_history(m, m.v)
  elseif sl.mk == "delta" then
    if iparam(tr, fx, 0) ~= 1 then D.msg = "set RMdelta to OUT" return D end
    local pair = iparam(tr, fx, 1)
    local b = 1024 + pair * 64
    D.lab = "DELTA " .. pair
    local sc = iparam(tr, fx, 3)
    D.rng = sc <= 0 and 10 or sc == 1 and 20 or 40
    local m = memory(sl.fx)
    D.m = m
    if alive(b + 3) then
      D.ok, D.v = true, gm(b + 5)
      if not alive(b) and gm(b + 8) == 0 then D.ok, D.v, D.msg = false, nil, "no IN on pair " .. pair return D end
    else D.v = 0 D.idle = true end
    push_history(m, D.v)
  elseif sl.mk == "probe" then
    local num = iparam(tr, fx, 0)
    local b = 8192 + num * 1536
    D.b, D.lab = b, "PROBE " .. num
    local len = math.min(32, math.floor(gm(b + 10)))
    if len > 0 then
      local t = {}
      for i = 1, len do t[i] = string.char(math.floor(gm(b + 15 + i)) & 255) end
      D.lab = table.concat(t)
    end
    D.view = iparam(tr, fx, 10)
    local rg = iparam(tr, fx, 4)
    D.rng = rg <= 0 and 60 or rg == 1 and 80 or 100
    D.top = BB.clamp(param(tr, fx, 8), D.rng - 140, 20)
    D.ok = alive(b)
    D.idle = not D.ok
    if sl.st == "vu" then
      if D.view == 0 then D.vu = { gm(b + 12) }
      elseif D.view == 1 then D.vu = { gm(b + 6), gm(b + 7) }
      else D.vu = { gm(b + 13), gm(b + 14) } end
      if D.idle then for i = 1, #D.vu do D.vu[i] = -100 end end
    elseif sl.st == "peak" then
      D.pk = D.idle and { -150, -150 } or { gm(b + 2), gm(b + 3) }
      D.hold = { gm(b + 4), gm(b + 5) }
    end
  elseif sl.mk == "tuner" then
    D.lab = "TUNER"
    if r.TrackFX_GetNumParams(tr, fx) < 21 or not (BB.param_name(tr, fx, 20):find("umber")) then
      D.msg = "update RMguitartuner"
      return D
    end
    local b = 59392 + iparam(tr, fx, 20) * 32
    D.ok = alive(b)
    if D.ok and gm(b + 2) == 1 then D.note, D.ct, D.hz = math.floor(gm(b + 3)), gm(b + 4), gm(b + 5) end
  end
  return D
end

---------------------------------------------------------------- drawing
local RED, YEL, WHITE = 0xE8553FFF, 0xF2D13CFF, 0xF2F3F5FF
local function second() return BB.get("color", "green") == "orange" and BBD.ACCENTS.green or BBD.ACCENTS.orange end

local function label_line(ImGui, ctx, dl, x, y, w, s, left, right, col)
  local C = BBD.C
  local rw = 0
  if right and right ~= "" then
    rw = ImGui.CalcTextSize(ctx, right)
    ImGui.DrawList_AddText(dl, x + w - 6 * s - rw, y + 4 * s, col or C.text, right)
  end
  local lw = w - rw - 16 * s
  if lw > 12 * s then ImGui.DrawList_AddText(dl, x + 6 * s, y + 4 * s, C.dim, BBD.fit(ImGui, ctx, left, lw)) end
end

local function text_mid(ImGui, ctx, dl, cx, cy, col, t)
  local tw, th = ImGui.CalcTextSize(ctx, t)
  ImGui.DrawList_AddText(dl, cx - tw / 2, cy - th / 2, col, t)
end

local function arc(ImGui, dl, cx, cy, rad, a, b, col, th)
  if b < a then a, b = b, a end
  if b - a < 0.002 then return end
  ImGui.DrawList_PathArcTo(dl, cx, cy, rad, a - pi / 2, b - pi / 2, 32)
  ImGui.DrawList_PathStroke(dl, col, 0, th)
end

-- geometry of a dial of half angle A drawn in x, y, w, h: pivot and radius
local function dial(x, y, w, h, A, s, top, side)
  local rad = math.min((w - 2 * side) / (2 * math.sin(A)), (h - top - 14 * s) / (1 - math.cos(A)))
  return x + w / 2, y + top + rad, rad
end

local function needle(ImGui, dl, cx, cy, rad, a, ybot, col, th)
  local sa, ca = math.sin(a), math.cos(a)
  local r0 = math.max(0, (cy - ybot) / ca)
  ImGui.DrawList_AddLine(dl, cx + r0 * sa, cy - r0 * ca, cx + (rad + 3) * sa, cy - (rad + 3) * ca, col, th)
end

local function fmt_db(v) if math.abs(v) < 0.05 then v = 0 end return string.format("%+.1f", v) end

local function draw_needle(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local A, k = 0.80, mini and 0.75 or 1
  local cx, cy, rad = dial(x, y, w, h, A, s, 34 * s * k, 22 * s * k)
  local yb = y + h - 4 * s
  ImGui.PushFont(ctx, F.s)
  for i = -10, 10 do
    local a, maj = i / 10 * A, i % 5 == 0
    local col = i == 0 and WHITE or i < 0 and acc or C.dim
    if not maj then col = BBD.alpha(col, 0.4) end
    if maj or w > 100 * s then
      local r2 = rad + (maj and 6 or 4) * s * k
      ImGui.DrawList_AddLine(dl, cx + rad * math.sin(a), cy - rad * math.cos(a), cx + r2 * math.sin(a), cy - r2 * math.cos(a), col, 1.2 * s)
    end
    if maj and not mini and (w > 100 * s or i % 10 == 0) then
      local r3, v = rad + 13 * s, math.abs(i / 10 * D.rng)
      text_mid(ImGui, ctx, dl, cx + r3 * math.sin(a), cy - r3 * math.cos(a), i > 0 and C.dim or col,
        v == math.floor(v) and string.format("%d", v) or string.format("%.1f", v))
    end
  end
  ImGui.PopFont(ctx)
  local v = D.v or 0
  local a = BB.clamp(v / D.rng, -1.05, 1.05) * A
  local th = 3 * s * k
  arc(ImGui, dl, cx, cy, rad - 4 * s * k, 0, a, D.ok and acc or C.dimmer, th)
  needle(ImGui, dl, cx, cy, rad - 1 * s, a, yb, D.ok and WHITE or C.dimmer, 1.8 * s)
end

local function draw_bar(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local v = D.v or 0
  if w > 130 * s then
    -- horizontal
    local x1, x2, yc = x + 10 * s, x + w - 10 * s, y + h * 0.58
    local bh = math.min(16 * s, h * 0.24)
    ImGui.DrawList_AddRectFilled(dl, x1, yc - bh / 2, x2, yc + bh / 2, C.arc_bg, 2 * s)
    local x0 = D.mk == "gr" and x2 or (x1 + x2) / 2
    local span = D.mk == "gr" and (x2 - x1) or (x2 - x1) / 2
    local xv = BB.clamp(x0 + v / D.rng * span, x1, x2)
    ImGui.DrawList_AddRectFilled(dl, math.min(x0, xv), yc - bh / 2, math.max(x0, xv), yc + bh / 2, D.ok and acc or C.dimmer, 2 * s)
    if D.mk ~= "gr" then ImGui.DrawList_AddLine(dl, x0, yc - bh, x0, yc + bh, WHITE, 1) end
    return
  end
  -- vertical: reduction goes down
  local y1, y2 = y + 22 * s, y + h - 8 * s
  local bw = math.min(18 * s, w * 0.3)
  local xc = x + w / 2 - (mini and 0 or 6 * s)
  ImGui.DrawList_AddRectFilled(dl, xc - bw / 2, y1, xc + bw / 2, y2, C.arc_bg, 2 * s)
  local y0 = D.mk == "gr" and y1 or (y1 + y2) / 2
  local span = D.mk == "gr" and (y2 - y1) or (y2 - y1) / 2
  local yv = BB.clamp(y0 - v / D.rng * span, y1, y2)
  ImGui.DrawList_AddRectFilled(dl, xc - bw / 2, math.min(y0, yv), xc + bw / 2, math.max(y0, yv), D.ok and acc or C.dimmer, 2 * s)
  if not mini then
    ImGui.PushFont(ctx, F.s)
    local n = D.mk == "gr" and 4 or 2
    for i = (D.mk == "gr" and 0 or -2), n do
      local yy = y0 + i * span / n
      ImGui.DrawList_AddLine(dl, xc + bw / 2 + 2 * s, yy, xc + bw / 2 + 5 * s, yy, C.dimmer, 1)
      if i % 2 == 0 then
        local t = string.format("%d", math.abs(i) * D.rng / n // 1)
        local _, th = ImGui.CalcTextSize(ctx, t)
        ImGui.DrawList_AddText(dl, xc + bw / 2 + 8 * s, BB.clamp(yy - th / 2, y1 - 4 * s, y2 - th + 3 * s), C.dim, t)
      end
    end
    ImGui.PopFont(ctx)
  end
  if D.mk ~= "gr" then ImGui.DrawList_AddLine(dl, xc - bw / 2 - 2 * s, y0, xc + bw / 2 + 2 * s, y0, WHITE, 1) end
end

local function draw_graph(ImGui, ctx, dl, F, x, y, w, h, D, s)
  local C, acc = BBD.C, BBD.accent()
  local x1, x2, y1, y2 = x + 6 * s, x + w - 6 * s, y + 20 * s, y + h - 6 * s
  ImGui.DrawList_AddRectFilled(dl, x1, y1, x2, y2, C.arc_bg, 2 * s)
  local gr = D.mk == "gr"
  local y0 = gr and y1 or (y1 + y2) / 2
  local span = gr and (y2 - y1) or (y2 - y1) / 2
  for i = gr and 1 or -1, 1 do
    local yy = y0 + i * span / 2
    if i ~= 0 then ImGui.DrawList_AddLine(dl, x1, yy, x2, yy, C.border_dim, 1) end
  end
  local m = D.m
  local n = math.max(20, math.min(HN, math.floor((x2 - x1) / 1.5)))
  local step = (x2 - x1) / n
  for i = 0, n - 1 do
    -- most recent on the right ; the strongest value of each group
    local a, b = math.floor(i * HN / n), math.floor((i + 1) * HN / n) - 1
    local v = 0
    for j = a, b do
      local e = m.h[(m.hn - HN + j) % HN + 1] or 0
      if math.abs(e) > math.abs(v) then v = e end
    end
    if math.abs(v) > 0.05 then
      local yv = BB.clamp(y0 - v / D.rng * span, y1, y2)
      ImGui.DrawList_AddRectFilled(dl, x1 + i * step, math.min(y0, yv), x1 + (i + 1) * step, math.max(y0, yv), BBD.alpha(acc, 0.8), 0)
    end
  end
  ImGui.DrawList_AddLine(dl, x1, y0, x2, y0, C.dimmer, 1)
end

local function vu_ang(v) return -0.75 + 1.5 * math.min(1.06, 10 ^ (v / 20) / 1.4125375) end
local VU_MARKS = { -20, -10, -7, -5, -3, 0, 3 }
local function draw_vu(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local k = mini and 0.75 or 1
  local cx, cy, rad = dial(x, y, w, h, 0.75, s, 34 * s * k, 22 * s * k)
  ImGui.PushFont(ctx, F.s)
  for _, mk in ipairs(VU_MARKS) do
    local a, col = vu_ang(mk), mk > 0 and RED or C.text
    ImGui.DrawList_AddLine(dl, cx + rad * math.sin(a), cy - rad * math.cos(a), cx + (rad + 5 * s * k) * math.sin(a), cy - (rad + 5 * s * k) * math.cos(a), col, 1.2 * s)
    if not mini and (w > 100 * s or mk == -20 or mk == 0 or mk == 3) then
      text_mid(ImGui, ctx, dl, cx + (rad + 12 * s) * math.sin(a), cy - (rad + 12 * s) * math.cos(a), mk > 0 and RED or C.dim, tostring(math.abs(mk)))
    end
  end
  ImGui.PopFont(ctx)
  arc(ImGui, dl, cx, cy, rad, -0.75, vu_ang(0), C.dimmer, 1.3 * s)
  arc(ImGui, dl, cx, cy, rad, vu_ang(0), 0.75, RED, 2.6 * s)
  local yb = y + h - 4 * s
  for i = #D.vu, 1, -1 do
    needle(ImGui, dl, cx, cy, rad - 1 * s, vu_ang(D.vu[i]), yb, D.idle and C.dimmer or i == 1 and acc or second(), 1.8 * s)
  end
end

local function draw_peak(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local LO = -60
  local function pos(db) return BB.clamp((db - LO) / -LO, 0, 1) end
  local horiz = w > 130 * s
  for ch = 1, 2 do
    local v, hd = D.pk[ch], D.hold[ch]
    local a, b, z1, z2
    if horiz then
      local bh = math.min(14 * s, (h - 30 * s) / 2.6)
      z1 = y + 24 * s + (ch - 1) * (bh + 5 * s)
      z2 = z1 + bh
      a, b = x + 10 * s, x + w - 10 * s
      ImGui.DrawList_AddRectFilled(dl, a, z1, b, z2, C.arc_bg, 1)
    else
      local bw = math.min(13 * s, w * 0.2)
      z1 = x + w / 2 + (ch == 1 and -bw - 1.5 * s or 1.5 * s) - (mini and 0 or 7 * s)
      z2 = z1 + bw
      a, b = y + h - 8 * s, y + 22 * s
      ImGui.DrawList_AddRectFilled(dl, z1, b, z2, a, C.arc_bg, 1)
    end
    local function seg(d1, d2, col)
      local p1, p2 = a + (b - a) * pos(d1), a + (b - a) * pos(math.min(d2, v))
      if v <= d1 then return end
      if horiz then ImGui.DrawList_AddRectFilled(dl, p1, z1, p2, z2, col, 0)
      else ImGui.DrawList_AddRectFilled(dl, z1, p2, z2, p1, col, 0) end
    end
    seg(LO, -9, acc) seg(-9, -1.5, YEL) seg(-1.5, 0.01, RED)
    if hd > LO then
      local p = a + (b - a) * pos(hd)
      if horiz then ImGui.DrawList_AddLine(dl, p, z1, p, z2, WHITE, 1.5 * s) else ImGui.DrawList_AddLine(dl, z1, p, z2, p, WHITE, 1.5 * s) end
    end
    if ch == 2 and not mini then
      ImGui.PushFont(ctx, F.s)
      for _, d in ipairs(horiz and { -48, -36, -24, -12, 0 } or { -48, -24, -12, 0 }) do
        local p, t = a + (b - a) * pos(d), tostring(-d)
        local tw, th = ImGui.CalcTextSize(ctx, t)
        if horiz then ImGui.DrawList_AddText(dl, BB.clamp(p - tw / 2, x, b - tw), z2 + 2 * s, C.dimmer, t)
        else ImGui.DrawList_AddText(dl, z2 + 5 * s, BB.clamp(p - th / 2, b - 4 * s, a - th + 3 * s), C.dimmer, t) end
      end
      ImGui.PopFont(ctx)
    end
  end
end

local FREQS = { 100, 1000, 10000 }
local function draw_spec(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local x1, x2, y1, y2 = x + 6 * s, x + w - 6 * s, y + 20 * s, y + h - 6 * s
  ImGui.DrawList_AddRectFilled(dl, x1, y1, x2, y2, C.arc_bg, 2 * s)
  for _, f in ipairs(FREQS) do
    local xx = x1 + (x2 - x1) * math.log(f / 20) / math.log(1000)
    ImGui.DrawList_AddLine(dl, xx, y1, xx, y2, C.border_dim, 1)
    if not mini and w > 130 * s then
      ImGui.PushFont(ctx, F.s)
      local t = f >= 1000 and (f // 1000) .. "k" or tostring(f)
      if xx + 2 * s + ImGui.CalcTextSize(ctx, t) <= x2 then ImGui.DrawList_AddText(dl, xx + 2 * s, y2 - 13 * s, C.dimmer, t) end
      ImGui.PopFont(ctx)
    end
  end
  for d = math.floor(D.top / 20) * 20, D.top - D.rng, -20 do
    local yy = y1 + (y2 - y1) * (D.top - d) / D.rng
    if yy > y1 + 1 then ImGui.DrawList_AddLine(dl, x1, yy, x2, yy, C.border_dim, 1) end
  end
  local n = math.max(24, math.min(240, math.floor((x2 - x1) / (2 * math.max(1, s)))))
  local function curve(off, col)
    if D.idle then col = C.dimmer end
    local fill, px, py = BBD.alpha(col, 0.18), nil, nil
    for i = 0, n - 1 do
      local a = math.floor(i * 239 / (n - 1) + 0.5)
      local v = gm(D.b + off + a)
      local xx = x1 + (x2 - x1) * i / (n - 1)
      local yy = y1 + (y2 - y1) * BB.clamp((D.top - v) / D.rng, 0, 1)
      if px then
        if py < y2 - 0.5 or yy < y2 - 0.5 then
          -- whole pixels: no visible seams between the columns
          local f1, f2 = math.floor(px), i == n - 1 and x2 or math.floor(xx)
          if f2 > f1 then ImGui.DrawList_AddRectFilled(dl, f1, (py + yy) / 2, f2, y2, fill, 0) end
          ImGui.DrawList_AddLine(dl, px, py, xx, yy, col, 1.3 * math.max(1, s * 0.9))
        end
      end
      px, py = xx, yy
    end
  end
  if D.view == 0 then curve(64, acc)
  else
    local o = D.view == 1 and 304 or 784
    curve(o, acc)
    curve(o + 240, second())
  end
end

local NOTES = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }
local function draw_tuner(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
  local C, acc = BBD.C, BBD.accent()
  local cx = x + w / 2
  local yb = y + h - (mini and 10 or 18) * s
  local half = w / 2 - 12 * s
  local on = D.note ~= nil
  local tuned = on and math.abs(D.ct) <= 2
  ImGui.PushFont(ctx, F.b or F.t)
  local name = on and (NOTES[D.note % 12 + 1] .. (D.note // 12 - 1)) or "--"
  local mid = (y + (mini and 15 or 18) * s + yb - (mini and 9 or 6) * s) / 2
  text_mid(ImGui, ctx, dl, cx, mid, on and (tuned and acc or C.text) or C.dimmer, name)
  ImGui.PopFont(ctx)
  if w > 100 * s and not mini then
    -- arrows: too low / too high
    local function tri(dir, lit)
      local ax = cx + dir * (half - 8 * s)
      ImGui.DrawList_AddTriangleFilled(dl, ax, mid - 8 * s, ax, mid + 8 * s, ax - dir * 11 * s, mid, lit)
    end
    tri(-1, tuned and acc or (on and D.ct < 0) and RED or C.led_off)
    tri(1, tuned and acc or (on and D.ct > 0) and RED or C.led_off)
  end
  ImGui.DrawList_AddRectFilled(dl, cx - half, yb - 1.5 * s, cx + half, yb + 1.5 * s, C.arc_bg, 1)
  for i = -5, 5 do
    local xx = cx + i / 5 * half
    ImGui.DrawList_AddLine(dl, xx, yb - (i == 0 and 6 or 3) * s, xx, yb + (i == 0 and 6 or 3) * s, i == 0 and C.text or C.dimmer, 1)
  end
  if on then
    local xx = cx + BB.clamp(D.ct / 50, -1, 1) * half
    ImGui.DrawList_AddRectFilled(dl, xx - 2.5 * s, yb - 7 * s, xx + 2.5 * s, yb + 7 * s, tuned and acc or math.abs(D.ct) < 10 and YEL or RED, 1.5 * s)
  end
end

-- one meter in x, y, w, h ; st = { hover, mini }
function BBM.draw(ImGui, ctx, dl, F, x, y, w, h, c, sl, s, st)
  local C, acc = BBD.C, BBD.accent()
  local mini = st.mini
  local bg = sl and C.cell or C.cell_empty
  if st.hover then bg = BBD.lighten(bg, 8) end
  ImGui.DrawList_AddRectFilled(dl, x, y, x + w, y + h, bg, 6 * s)
  if not sl then
    ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, C.border_dim, 6 * s, 0, 1)
    ImGui.PushFont(ctx, F.s)
    text_mid(ImGui, ctx, dl, x + w / 2, y + h / 2, C.dimmer, "+ meter")
    ImGui.PopFont(ctx)
    return nil
  end
  local D = BBM.read(c, sl)
  local lab = (sl.lab and sl.lab ~= "") and sl.lab or D.lab
  local val, vcol
  ImGui.DrawList_PushClipRect(dl, x, y, x + w, y + h, true)
  if D.msg then
    ImGui.PushFont(ctx, F.s)
    text_mid(ImGui, ctx, dl, x + w / 2, y + h / 2 + 4 * s, D.missing and C.missing or C.dim, BBD.fit(ImGui, ctx, D.msg, w - 8 * s))
    ImGui.PopFont(ctx)
  elseif D.mk == "tuner" then
    draw_tuner(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
    if D.note then val, vcol = math.abs(D.ct) < 0.5 and "0 ct" or string.format("%+.0f ct", D.ct), math.abs(D.ct) <= 2 and acc or C.text end
  elseif sl.st == "spec" then
    draw_spec(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
    if D.view > 0 then val, vcol = D.view == 1 and "L / R" or "M / S", acc end
  elseif sl.st == "vu" then
    draw_vu(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
    local t = {}
    for i, v in ipairs(D.vu) do t[i] = v < -60 and "--" or fmt_db(v) end
    val = table.concat(t, " / ")
  elseif sl.st == "peak" then
    draw_peak(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
    local mx = math.max(D.hold[1], D.hold[2])
    val, vcol = mx < -90 and "-inf" or string.format("%.1f", mx), mx > -0.05 and RED or C.text
  else
    if sl.st == "needle" then draw_needle(ImGui, ctx, dl, F, x, y, w, h, D, s, mini)
    elseif sl.st == "graph" then draw_graph(ImGui, ctx, dl, F, x, y, w, h, D, s)
    else draw_bar(ImGui, ctx, dl, F, x, y, w, h, D, s, mini) end
    val, vcol = D.ok and fmt_db(D.v or 0) or "--", acc
  end
  ImGui.PushFont(ctx, F.s)
  if mini and w < 60 * s then label_line(ImGui, ctx, dl, x - 3 * s, y - 2 * s, w + 6 * s, s, "", val or lab, vcol)
  else label_line(ImGui, ctx, dl, x, y - (mini and 2 * s or 0), w, s, lab, val, vcol) end
  ImGui.PopFont(ctx)
  ImGui.DrawList_PopClipRect(dl)
  ImGui.DrawList_AddRect(dl, x, y, x + w, y + h, D.missing and C.missing or C.border, 6 * s, 0, 1)
  return D
end
