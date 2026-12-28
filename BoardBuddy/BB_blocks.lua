-- @noindex
-- ReNo Mellow - Board Buddy : blocks of the window (banks of 4 cells), shown or hidden and placed on a grid.
BBK = {}

-- id, kind, first slot, name, slots
BBK.LIST = {
  { id = "K1", kind = "K", from = 0,  name = "KNOBS 1A",   sub = "K01 - K04" },
  { id = "K2", kind = "K", from = 4,  name = "KNOBS 1B",   sub = "K05 - K08" },
  { id = "K3", kind = "K", from = 8,  name = "KNOBS 2A",   sub = "K09 - K12" },
  { id = "K4", kind = "K", from = 12, name = "KNOBS 2B",   sub = "K13 - K16" },
  { id = "S1", kind = "S", from = 0,  name = "SWITCHES 1", sub = "S01 - S04" },
  { id = "S2", kind = "S", from = 4,  name = "SWITCHES 2", sub = "S05 - S08" },
  { id = "M1", kind = "M", from = 0,  name = "METERS 1",   sub = "4 cells" },
  { id = "M2", kind = "M", from = 4,  name = "METERS 2",   sub = "4 cells" },
}
BBK.BY = {}
for _, b in ipairs(BBK.LIST) do BBK.BY[b.id] = b end

-- ready-made layouts: lines of blocks
BBK.PRESETS = {
  { "Rows of 8", { { "M1", "M2" }, { "K1", "K2" }, { "K3", "K4" }, { "S1", "S2" } } },
  { "Wide",      { { "K1", "K3", "S1", "M1" }, { "K2", "K4", "S2", "M2" } } },
  { "Column",    { { "M1" }, { "M2" }, { "K1" }, { "K2" }, { "K3" }, { "K4" }, { "S1" }, { "S2" } } },
}
BBK.MAX = 8
local HEIGHT = { K = 112, S = 96, M = 104 }
local CELL, CELL_MIN, GAP, COL_GAP = 84, 62, 6, 20
BBK.CELL, BBK.GAP = CELL, GAP

local function from_lines(lines)
  local P = {}
  for y, line in ipairs(lines) do for x, id in ipairs(line) do P[id] = { x = x, y = y, on = true } end end
  return P
end

-- no empty line or column left in the grid
local function pack(P)
  for _, k in ipairs({ "x", "y" }) do
    local used, map, n = {}, {}, 0
    for _, b in pairs(P) do used[b[k]] = true end
    for i = 1, BBK.MAX + 1 do if used[i] then n = n + 1 map[i] = n end end
    for _, b in pairs(P) do b[k] = map[b[k]] end
  end
  return P
end

local cache_s, cache
-- places of the blocks: { K1 = { x, y, on }, ... }
function BBK.get()
  local s = BB.get("blocks", "")
  if cache and s == cache_s then return cache end
  local P, taken, n = {}, {}, 0
  for id, x, y, on in s:gmatch("(%w+):(%d+),(%d+),([01])") do
    x, y = tonumber(x), tonumber(y)
    local key = x .. "," .. y
    if BBK.BY[id] and not P[id] and not taken[key] and x >= 1 and y >= 1 and x <= BBK.MAX and y <= BBK.MAX then
      P[id], taken[key], n = { x = x, y = y, on = on == "1" }, true, n + 1
    end
  end
  if n ~= #BBK.LIST then
    -- first run: same look as before (settings of version 1.3)
    P = from_lines(BBK.PRESETS[BB.get("win_layout", "rows") == "wide" and 2 or 1][2])
    if not BB.flag("meters", true) then P.M1.on, P.M2.on = false, false end
  end
  cache_s, cache = s, pack(P)
  return cache
end

function BBK.save(P)
  pack(P)
  local t = {}
  for _, b in ipairs(BBK.LIST) do
    local p = P[b.id]
    t[#t + 1] = string.format("%s:%d,%d,%d", b.id, p.x, p.y, p.on and 1 or 0)
  end
  cache = nil
  BB.set("blocks", table.concat(t, ";"))
end

function BBK.show(id, on) local P = BBK.get() P[id].on = on BBK.save(P) end
function BBK.show_all() local P = BBK.get() for _, p in pairs(P) do p.on = true end BBK.save(P) end

-- a ready-made layout keeps the hidden blocks hidden
function BBK.preset(i)
  local old, P = BBK.get(), from_lines(BBK.PRESETS[i][2])
  for id, p in pairs(P) do p.on = old[id].on end
  BBK.save(P)
end

function BBK.at(P, x, y) for id, p in pairs(P) do if p.x == x and p.y == y then return id end end end

-- moves a block; the one already there takes its place
function BBK.move(id, x, y)
  local P = BBK.get()
  local p, other = P[id], BBK.at(P, x, y)
  if other == id then return end
  if other then P[other].x, P[other].y = p.x, p.y end
  p.x, p.y = x, y
  BBK.save(P)
end

function BBK.extent(P)
  local mx, my = 1, 1
  for _, p in pairs(P) do mx, my = math.max(mx, p.x), math.max(my, p.y) end
  return mx, my
end

-- number of columns shown (the empty ones are closed up)
local function columns(P)
  local map, n = {}, 0
  for x = 1, BBK.MAX do
    for _, p in pairs(P) do if p.on and p.x == x then n = n + 1 map[x] = n break end end
  end
  return map, n
end

local function width(n, cw) return n * (4 * cw + 3 * GAP) + math.max(0, n - 1) * COL_GAP end

function BBK.width(cw)
  local _, n = columns(BBK.get())
  return width(math.max(1, n), cw)
end

-- in a docker: narrower cells, then a smaller size, so that the blocks fit its width
function BBK.fit(pct, sizes, dock_w)
  if not dock_w then return pct, CELL end
  local _, n = columns(BBK.get())
  n = math.max(1, n)
  local best = pct
  for i = #sizes, 1, -1 do
    if sizes[i] <= pct then
      best = sizes[i]
      if dock_w * 100 / best - 20 >= width(n, CELL_MIN) then break end
    end
  end
  local free = dock_w * 100 / best - 20
  return best, BB.clamp(CELL - (width(n, CELL) - free) / (4 * n), CELL_MIN, CELL)
end

-- blocks shown, in pixels: { K1 = { x, y, h } }, width, height
function BBK.place(cw, s)
  local P = BBK.get()
  local map, n = columns(P)
  local out, y, prev = {}, 0, nil
  local bw = 4 * cw + 3 * GAP * s
  for line = 1, BBK.MAX do
    local h, kinds = 0, ""
    for _, b in ipairs(BBK.LIST) do
      local p = P[b.id]
      if p.on and p.y == line then
        h = math.max(h, HEIGHT[b.kind])
        if not kinds:find(b.kind) then kinds = kinds .. b.kind end
      end
    end
    if h > 0 then
      if prev then y = y + (prev:find("[" .. kinds .. "]") and GAP or 2 * GAP) * s end
      for id, p in pairs(P) do
        if p.on and p.y == line then out[id] = { x = (map[p.x] - 1) * (bw + COL_GAP * s), y = y, h = h * s } end
      end
      y, prev = y + h * s, kinds
    end
  end
  return out, math.max(1, n) * bw + math.max(0, n - 1) * COL_GAP * s, y
end

-- how the 8 meter cells follow each other:
-- "row" = side by side (a meter can run over both blocks), "stack" = METERS 2 right under METERS 1
-- (a meter can take the whole 4 x 2), "split" = apart
function BBK.meter_mode()
  local P = BBK.get()
  local a, b = P.M1, P.M2
  if not (a.on and b.on) then return "split" end
  local map = columns(P)
  if a.y == b.y and map[b.x] == map[a.x] + 1 then return "row" end
  if a.x == b.x and b.y > a.y then
    for _, p in pairs(P) do
      if p.on and p.y > a.y and p.y < b.y then return "split" end
    end
    return "stack"
  end
  return "split"
end
function BBK.meter_shown(n) return BBK.get()[n > 4 and "M2" or "M1"].on end
