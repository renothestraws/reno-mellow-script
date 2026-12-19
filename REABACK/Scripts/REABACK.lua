-- @description REABACK (backing tracks on stage: setlist of regions, transport, remote control)
-- @author ReNo Mellow
-- @version 1.22
-- @about Setlist de scène pour lancer les backing tracks : une chanson = une région mère. Liste des régions réordonnable par glisser-déposer avec renumérotation des IDs (régions filles = ID mère x 100 + n), sets de régions, gros bouton Play/Stop, Previous / Next, Live loop, Metronome, Count-in, Smooth seek, External Synchronization, export txt. Colonne « At end » : pour chaque chanson Stop, Pause (N secondes puis relance automatique) ou Continue, mémorisé par set ; boucle automatique des régions filles (infinie ou N tours) ; action Launch now. Contrôle à distance depuis un téléphone (REABACK.html) et prompteur de paroles / accords pour tablette (Reaback-prompter.html) via l'interface web de REAPER. Fournit aussi le project template ReaBack et les icônes de barre d'outils. Nécessite l'extension ReaImGui (ReaPack > ReaTeam Extensions) ; SWS conseillée, js_ReaScriptAPI optionnelle.
-- @changelog Liste adaptée aux fenêtres étroites (dock, écran de portable à 125-150 %) : la colonne Name garde une largeur minimale ; New ID n'apparaît que si l'ordre a changé, Duration perd les millisecondes (visibles au survol) et At end devient un menu compact par ligne (durée de pause réglée dans le menu).
-- @provides
--   [main] Scripts/REABACK_PlayStop.lua
--   [main] Scripts/REABACK_Stop.lua
--   [main] Scripts/REABACK_Previous.lua
--   [main] Scripts/REABACK_Next.lua
--   [main] Scripts/REABACK_LiveLoop.lua
--   [main] Scripts/REABACK_LaunchNow.lua
--   [main] Scripts/Reaback Set up.lua
--   [main] Scripts/Reaback-prompter.lua
--   Scripts/Reaback_BBeat_export.lua
--   Scripts/Reaback_LivePrefs.lua
--   [webinterface] reaper_www_root/REABACK.html > REABACK.html
--   [webinterface] reaper_www_root/Reaback-prompter.html > Reaback-prompter.html
--   [projecttpl] ProjectTemplates/ReaBack.rpp > ReaBack.rpp
--   [data] Data/toolbar_icons/REABACK.png > toolbar_icons/REABACK.png
--   [data] Data/toolbar_icons/REABACK_LiveLoop.png > toolbar_icons/REABACK_LiveLoop.png
--   [data] Data/toolbar_icons/REABACK_LaunchNow.png > toolbar_icons/REABACK_LaunchNow.png
--   [data] Data/toolbar_icons/REABACK_Next.png > toolbar_icons/REABACK_Next.png
--   [data] Data/toolbar_icons/REABACK_PlayStop.png > toolbar_icons/REABACK_PlayStop.png
--   [data] Data/toolbar_icons/REABACK_Previous.png > toolbar_icons/REABACK_Previous.png
--   [data] Data/toolbar_icons/REABACK_Stop.png > toolbar_icons/REABACK_Stop.png
--   [data] Data/toolbar_icons/Reaback-prompter.png > toolbar_icons/Reaback-prompter.png
--   [data] Data/toolbar_icons/Reaback_Set_up.png > toolbar_icons/Reaback_Set_up.png
--   [data] Data/toolbar_icons/REABACK_Toolbar.png > toolbar_icons/REABACK_Toolbar.png
--   [data] Data/toolbar_icons/150/REABACK.png > toolbar_icons/150/REABACK.png
--   [data] Data/toolbar_icons/150/REABACK_LiveLoop.png > toolbar_icons/150/REABACK_LiveLoop.png
--   [data] Data/toolbar_icons/150/REABACK_LaunchNow.png > toolbar_icons/150/REABACK_LaunchNow.png
--   [data] Data/toolbar_icons/150/REABACK_Next.png > toolbar_icons/150/REABACK_Next.png
--   [data] Data/toolbar_icons/150/REABACK_PlayStop.png > toolbar_icons/150/REABACK_PlayStop.png
--   [data] Data/toolbar_icons/150/REABACK_Previous.png > toolbar_icons/150/REABACK_Previous.png
--   [data] Data/toolbar_icons/150/REABACK_Stop.png > toolbar_icons/150/REABACK_Stop.png
--   [data] Data/toolbar_icons/150/Reaback-prompter.png > toolbar_icons/150/Reaback-prompter.png
--   [data] Data/toolbar_icons/150/Reaback_Set_up.png > toolbar_icons/150/Reaback_Set_up.png
--   [data] Data/toolbar_icons/150/REABACK_Toolbar.png > toolbar_icons/150/REABACK_Toolbar.png
--   [data] Data/toolbar_icons/200/REABACK.png > toolbar_icons/200/REABACK.png
--   [data] Data/toolbar_icons/200/REABACK_LiveLoop.png > toolbar_icons/200/REABACK_LiveLoop.png
--   [data] Data/toolbar_icons/200/REABACK_LaunchNow.png > toolbar_icons/200/REABACK_LaunchNow.png
--   [data] Data/toolbar_icons/200/REABACK_Next.png > toolbar_icons/200/REABACK_Next.png
--   [data] Data/toolbar_icons/200/REABACK_PlayStop.png > toolbar_icons/200/REABACK_PlayStop.png
--   [data] Data/toolbar_icons/200/REABACK_Previous.png > toolbar_icons/200/REABACK_Previous.png
--   [data] Data/toolbar_icons/200/REABACK_Stop.png > toolbar_icons/200/REABACK_Stop.png
--   [data] Data/toolbar_icons/200/Reaback-prompter.png > toolbar_icons/200/Reaback-prompter.png
--   [data] Data/toolbar_icons/200/Reaback_Set_up.png > toolbar_icons/200/Reaback_Set_up.png
--   [data] Data/toolbar_icons/200/REABACK_Toolbar.png > toolbar_icons/200/REABACK_Toolbar.png
--[[
 * Name        : REABACK
 * Description : Lists the project's regions, reorders them by drag and drop and renumbers their
 *               IDs following the list order (nested regions get parent ID x 100 + n), manages
 *               region sets saved in the project, click = go to/time-select, double-click = play
 *               (smooth seek), playing region in yellow/bigger, regions covered by the time
 *               selection in green/italic, big Play/Stop button,
 *               Alt+click to disable/enable a region, and export of the list to .txt.
 * Requires    : ReaImGui extension (ReaPack > ReaTeam Extensions > ReaImGui)
 * Optional    : js_ReaScriptAPI ("Save as" dialog for the export)
--]]

local TITLE = "REABACK"
local EXT   = "RegionIDManager"   -- nom de section pour les region sets (stockés dans le .rpp)

-- A region whose ID is >= DISABLED_BASE is a disabled region (ID = DISABLED_BASE + its previous ID).
-- Computed IDs (top-level 1..N, nested = parent x 100 + n) must therefore stay below DISABLED_BASE.
local DISABLED_BASE = 10000

if not reaper.ImGui_GetBuiltinPath then
  reaper.MB("This script requires the ReaImGui extension.\n\n" ..
            "Install it via ReaPack (ReaTeam Extensions > ReaImGui), then restart REAPER.",
            TITLE, 0)
  return
end

package.path = reaper.ImGui_GetBuiltinPath() .. '/?.lua'
local ImGui = require 'imgui' '0.9.2'

------------------------------------------------------------------------
-- État
------------------------------------------------------------------------
local ctx  = ImGui.CreateContext(TITLE)
local FONT_SIZE, FONT_BIG = 14, 20
local font      = ImGui.CreateFont('sans-serif', FONT_SIZE)
local fontBig   = ImGui.CreateFont('sans-serif', FONT_BIG)
local fontIt    = ImGui.CreateFont('sans-serif', FONT_SIZE, ImGui.FontFlags_Italic)
local fontBigIt = ImGui.CreateFont('sans-serif', FONT_BIG,  ImGui.FontFlags_Italic)
for _, f in ipairs({ font, fontBig, fontIt, fontBigIt }) do ImGui.Attach(ctx, f) end

local list           = {}     -- régions dans l'ordre affiché
local selected       = {}     -- [key] = true
local lastClickedKey = nil
local sets           = {}     -- region sets du projet
local selSetId       = nil
local newSetName     = ""
local applyOnLoad    = false
local lastCount      = -1
local lastProj       = nil
local status         = ""

-- Playback engine state ("At end" of the songs, automatic loops of nested regions, pause countdown)
local ENG = {
  cur = nil,          -- song being played: { key, pos, rend, a, s, nextKey }
  lastPos = nil,      -- play position at the previous tick
  lastPlaying = false,
  lastRep = nil,      -- repeat state at the previous tick (nil = unknown)
  pending = nil,      -- region the user asked to go to while playing: { key, pos, rend, t }
  contDone = false,   -- the jump of a "Continue" to a non-adjacent song has been queued
  cd = nil,           -- pause countdown: { t0, secs }
  engaged = nil,      -- key of the nested region looped by the engine
  wraps = {},         -- [key] = completed turns of a looped region
  released = {},      -- [key] = loop released for this pass (cleared when the play position leaves it)
  lastTs = nil,       -- last time selection written by the engine ("s|e")
}

local tops, rows, targets = {}, {}, {}   -- régions principales / lignes affichées / nouveaux IDs
local nestedCount, activeTops, disabledCount = 0, 0, 0
local overflow = false                   -- true = a computed ID would reach DISABLED_BASE
local dirty = true                       -- true = structure à recalculer

local COL_ORANGE = 0xFFB347FF
local COL_BLUE   = 0x8EC5FFFF
local COL_NESTED_BG = 0x4A7BA838
local COL_GREEN  = 0x7FD17FFF
local COL_YELLOW   = 0xFFE81AFF      -- région en cours de lecture
local COL_SELGREEN = 0x3DDC5AFF      -- région couverte par la sélection temporelle
local COL_RED      = 0xFF4D4DFF      -- région désactivée

------------------------------------------------------------------------
-- Utilitaires
------------------------------------------------------------------------
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

local function fmt_time(s)
  s = math.max(0, s or 0)
  local ms = math.floor(s * 1000 + 0.5)
  local h = math.floor(ms / 3600000); ms = ms - h * 3600000
  local m = math.floor(ms / 60000);   ms = ms - m * 60000
  local sec = math.floor(ms / 1000);  ms = ms - sec * 1000
  if h > 0 then return string.format("%d:%02d:%02d.%03d", h, m, sec, ms) end
  return string.format("%d:%02d.%03d", m, sec, ms)
end

-- Short form (no milliseconds), used when the window is narrow
local function fmt_time_short(s)
  local t = math.floor(math.max(0, s or 0) + 0.5)
  local h = math.floor(t / 3600); t = t - h * 3600
  local m = math.floor(t / 60);   t = t - m * 60
  if h > 0 then return string.format("%d:%02d:%02d", h, m, t) end
  return string.format("%d:%02d", m, t)
end

local function tip(text)
  if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, text) end
end

-- Clé stable d'une région : son GUID (survit aux changements d'ID, de nom, de position)
local function region_key(idx, pos, rgnend)
  local ok, guid = reaper.GetSetProjectInfo_String(0, "MARKER_GUID:" .. idx, "", false)
  if ok and guid and guid ~= "" then return guid end
  return string.format("pos:%.9f-%.9f", pos, rgnend)
end

local function read_regions()
  local out = {}
  local total = reaper.CountProjectMarkers(0)
  for i = 0, total - 1 do
    local ret, isrgn, pos, rgnend, name, id, color = reaper.EnumProjectMarkers3(0, i)
    if ret and ret > 0 and isrgn then
      out[#out + 1] = {
        key = region_key(i, pos, rgnend), id = id, name = name or "",
        pos = pos, rgnend = rgnend, dur = rgnend - pos, color = color,
        disabled = id >= DISABLED_BASE,
      }
    end
  end
  return out
end

-- Imbrication : a contient strictement b (bords identiques = pas imbriquées)
local EPS = 1e-6
local function contains(a, b)
  if a == b then return false end
  if a.pos <= b.pos + EPS and b.rgnend <= a.rgnend + EPS then
    return (b.pos - a.pos > EPS) or (a.rgnend - b.rgnend > EPS)
  end
  return false
end

-- Recalcule parents/enfants, lignes affichées et nouveaux IDs.
-- Régions principales : 1..N dans l'ordre de la liste.
-- Régions imbriquées  : ID de la mère x 100 + n (n = rang par position dans le temps).
local function rebuild()
  dirty = false
  for _, r in ipairs(list) do r.parent = nil; r.children = {} end
  -- Une région désactivée n'est ni mère ni enfant : elle reste une ligne à part, hors numérotation.
  for _, b in ipairs(list) do
    if not b.disabled then
      local best
      for _, a in ipairs(list) do
        if not a.disabled and contains(a, b) and (not best or a.dur < best.dur) then
          best = a                       -- mère directe = la plus petite
        end
      end
      b.parent = best
      if best then best.children[#best.children + 1] = b end
    end
  end

  tops, rows, targets, nestedCount, activeTops, disabledCount = {}, {}, {}, 0, 0, 0
  overflow = false
  for _, r in ipairs(list) do
    if r.parent then nestedCount = nestedCount + 1 else tops[#tops + 1] = r end
    table.sort(r.children, function(x, y)
      if x.pos ~= y.pos then return x.pos < y.pos end
      if x.rgnend ~= y.rgnend then return x.rgnend < y.rgnend end
      return x.key < y.key
    end)
  end

  local function assign(r, id, depth, topIdx)
    targets[r.key] = id
    if id >= DISABLED_BASE then overflow = true end
    rows[#rows + 1] = { r = r, depth = depth, top = topIdx }
    for k, c in ipairs(r.children) do assign(c, id * 100 + k, depth + 1, topIdx) end
  end
  local n = 0
  for i, r in ipairs(tops) do
    if r.disabled then
      disabledCount = disabledCount + 1
      targets[r.key] = r.id              -- inchangé
      rows[#rows + 1] = { r = r, depth = 0, top = i }
    else
      n = n + 1
      assign(r, n, 0, i)
    end
  end
  activeTops = n
end

local function is_pending()
  if dirty then rebuild() end
  for _, r in ipairs(list) do
    if not r.disabled and r.id ~= targets[r.key] then return true end
  end
  return false
end

------------------------------------------------------------------------
-- Region sets (stockés dans le projet via ProjExtState)
------------------------------------------------------------------------
local function esc(s)
  return (s:gsub("[^%w]", function(c) return string.format("%%%02X", c:byte()) end))
end
local function unesc(s)
  return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

-- "At end" settings, stored in the project (one key per region GUID) and copied into each set:
--   song (top-level region) : "E_<guid>" = "S" (stop) | "P<seconds>" (pause, then play) | "C" (continue)
--   nested region           : "L_<guid>" = "0" (loop until released) | "<n>" (loop n turns); no key = no loop
-- (The old "C_<guid>" comments are left untouched in the project, they are simply no longer shown.)
local PAUSE_DEFAULT, PAUSE_MAX = 4, 600
local LOOP_MAX = 16
local endActs, loops = {}, {}

local function parse_end(v)                    -- "S" / "P4" / "C" -> "S" | "P" | "C", seconds
  v = v or ""
  local a, n = v:sub(1, 1), tonumber(v:sub(2))
  if a == "C" then return "C", PAUSE_DEFAULT end
  if a == "P" then return "P", math.max(1, math.min(PAUSE_MAX, math.floor(n or PAUSE_DEFAULT))) end
  return "S", PAUSE_DEFAULT
end
local function end_str(a, s)
  if a == "P" then return "P" .. math.floor(s or PAUSE_DEFAULT) end
  return a == "C" and "C" or "S"
end

local function load_endsettings()
  endActs, loops = {}, {}
  local i = 0
  while true do
    local ok, k, v = reaper.EnumProjExtState(0, EXT, i)
    if not ok then break end
    if v ~= "" then
      local p = k:sub(1, 2)
      if p == "E_" then endActs[k:sub(3)] = v
      elseif p == "L_" and tonumber(v) then loops[k:sub(3)] = math.floor(tonumber(v)) end
    end
    i = i + 1
  end
end

local function get_end(key) return parse_end(endActs[key]) end
local function set_end(key, a, s)
  local v = end_str(a, s)
  if v == "S" and (endActs[key] or "S") == "S" then return end
  endActs[key] = (v ~= "S") and v or nil
  reaper.SetProjExtState(0, EXT, "E_" .. key, v ~= "S" and v or "")   -- empty value removes the key
  reaper.MarkProjectDirty(0)
end
local function get_loop(key) return loops[key] end                     -- nil = no loop, 0 = until released
local function set_loop(key, n)
  if n ~= nil then n = math.max(0, math.min(LOOP_MAX, math.floor(n))); if n == 1 then n = 2 end end
  if loops[key] == n then return end
  loops[key] = n
  reaper.SetProjExtState(0, EXT, "L_" .. key, n and tostring(n) or "")
  reaper.MarkProjectDirty(0)
end

-- Un set mémorise, pour chaque région : clé (GUID), position, fin, couleur, nom, réglage de fin, boucle,
-- état (1 = désactivée, 0 = active).
-- Format : nom|clé~début~fin~couleur~nom~fin~boucle~état;clé~...
-- (les formats plus anciens "clé~début~fin~couleur~nom" et "clé;clé" restent lisibles)
local function serialize_set(name, entries)
  local parts = {}
  for _, e in ipairs(entries) do
    if e.pos then
      local off = (e.off == true and "1") or (e.off == false and "0") or ""
      parts[#parts + 1] = string.format("%s~%.10f~%.10f~%d~%s~%s~%s~%s", e.key, e.pos, e.rgnend,
        math.floor(e.color or 0), esc(e.name or ""), e.ea or "S", e.lp and tostring(e.lp) or "", off)
    else
      parts[#parts + 1] = e.key
    end
  end
  return esc(name) .. "|" .. table.concat(parts, ";")
end

-- REAPER hands back project ExtState values cut at about 4 KB: a long set (40 regions and more) lost its last
-- regions. A set is therefore stored in pieces of SET_CHUNK characters: "S<n>", then "S<n>_2", "S<n>_3"...
local SET_CHUNK = 1500

local function delete_set_keys(id)
  reaper.SetProjExtState(0, EXT, id, "")
  local k = 2
  while true do
    local _, v = reaper.GetProjExtState(0, EXT, id .. "_" .. k)
    if not v or v == "" then break end
    reaper.SetProjExtState(0, EXT, id .. "_" .. k, "")
    k = k + 1
  end
end

local function write_set(id, name, entries)
  delete_set_keys(id)
  local data = serialize_set(name, entries)
  local n = 1
  for i = 1, #data, SET_CHUNK do
    reaper.SetProjExtState(0, EXT, n == 1 and id or (id .. "_" .. n), data:sub(i, i + SET_CHUNK - 1))
    n = n + 1
  end
end

-- Number of active regions in a set (sets saved before 1.18 do not know: all their regions are counted)
local function set_count(st)
  local n = 0
  for _, e in ipairs(st.entries) do if e.off ~= true then n = n + 1 end end
  return n
end

local function load_sets()
  sets = {}
  local all, order = {}, {}
  local i = 0
  while true do
    local ok, k, v = reaper.EnumProjExtState(0, EXT, i)
    if not ok then break end
    all[k] = v
    order[#order + 1] = k
    i = i + 1
  end
  for _, k in ipairs(order) do
    local v = all[k]
    if k:match("^S%d+$") then
      local n = 2
      while all[k .. "_" .. n] do v = v .. all[k .. "_" .. n]; n = n + 1 end
      local namep, keysp = v:match("^([^|]*)|(.*)$")
      if namep then
        local entries = {}
        for ent in keysp:gmatch("[^;]+") do
          local key, p, e, c, n, ea, lp, off =
            ent:match("^([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)$")
          if not key then
            key, p, e, c, n, ea, lp = ent:match("^([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)$")
          end
          if not key then
            key, p, e, c, n = ent:match("^([^~]*)~([^~]*)~([^~]*)~([^~]*)~([^~]*)$")
          end
          if key and tonumber(p) and tonumber(e) then
            entries[#entries + 1] = { key = key, pos = tonumber(p), rgnend = tonumber(e),
                                      color = tonumber(c) or 0, name = unesc(n),
                                      ea = ea, lp = lp and tonumber(lp) or nil, hasEnd = ea ~= nil,
                                      off = (off == "1" and true) or nil }
            if off == "0" then entries[#entries].off = false end
          else
            entries[#entries + 1] = { key = ent }      -- ancien format : pas de données de restauration
          end
        end
        sets[#sets + 1] = { id = k, num = tonumber(k:sub(2)), name = unesc(namep), entries = entries }
      end
    end
  end
  table.sort(sets, function(a, b) return a.name:lower() < b.name:lower() end)
  local still = false
  for _, s in ipairs(sets) do if s.id == selSetId then still = true end end
  if not still then selSetId = nil end
end

local function current_set()
  for _, s in ipairs(sets) do if s.id == selSetId then return s end end
end

------------------------------------------------------------------------
-- Synchronisation liste <-> projet
------------------------------------------------------------------------
local function sync(force)
  local proj = reaper.EnumProjects(-1)
  local cnt  = reaper.GetProjectStateChangeCount(0)
  if not force and proj == lastProj and cnt == lastCount then return end

  if proj ~= lastProj then          -- changement d'onglet de projet
    list, selected, lastClickedKey = {}, {}, nil
    lastProj = proj
    load_sets()
    load_endsettings()
  end
  lastCount = cnt

  local fresh = read_regions()
  table.sort(fresh, function(a, b) return a.id < b.id end)
  local byKey = {}
  for _, r in ipairs(fresh) do byKey[r.key] = r end

  local newlist, used = {}, {}
  for _, old in ipairs(list) do          -- conserve l'ordre choisi par l'utilisateur
    local f = byKey[old.key]
    if f then newlist[#newlist + 1] = f; used[old.key] = true end
  end
  for _, f in ipairs(fresh) do           -- nouvelles régions à la fin
    if not used[f.key] then newlist[#newlist + 1] = f end
  end
  list = newlist
  dirty = true

  for k in pairs(selected) do if not byKey[k] then selected[k] = nil end end
end

------------------------------------------------------------------------
-- Actions
------------------------------------------------------------------------
local function locate(key, cache)
  local i = cache[key]
  if i then
    local ret, isrgn, pos, rgnend = reaper.EnumProjectMarkers3(0, i)
    if ret and ret > 0 and isrgn and region_key(i, pos, rgnend) == key then return i end
  end
  local total = reaper.CountProjectMarkers(0)
  for j = 0, total - 1 do
    local ret, isrgn, pos, rgnend = reaper.EnumProjectMarkers3(0, j)
    if ret and ret > 0 and isrgn then cache[region_key(j, pos, rgnend)] = j end
  end
  return cache[key]
end

local function set_region_id(key, newid, cache)
  local idx = locate(key, cache)
  if not idx then return false end
  local _, isrgn, pos, rgnend, name, _, color = reaper.EnumProjectMarkers3(0, idx)
  return reaper.SetProjectMarkerByIndex2(0, idx, true, pos, rgnend, newid, name, color, 0)
end

local function rename_region(key, newname)
  local idx = locate(key, {})
  if not idx then return false end
  local _, isrgn, pos, rgnend, _, id, color = reaper.EnumProjectMarkers3(0, idx)
  reaper.Undo_BeginBlock()
  local ok = reaper.SetProjectMarkerByIndex2(0, idx, true, pos, rgnend, id, newname, color, 0)
  reaper.UpdateTimeline()
  reaper.UpdateArrange()
  reaper.Undo_EndBlock("Rename region", -1)
  sync(true)
  status = ok and string.format("Region renamed to '%s'.", newname) or "Failed: the region could not be renamed."
  return ok
end

local function apply_ids()
  if #list == 0 then return end
  if not is_pending() then
    status = "IDs already match the list order."
    return
  end
  if dirty then rebuild() end
  local nnested = nestedCount
  local enabled = {}
  for _, r in ipairs(list) do if not r.disabled then enabled[#enabled + 1] = r end end
  if #enabled == 0 then status = "No active region to renumber."; return end
  local maxid, seen = 0, {}
  for _, r in ipairs(list) do if r.id > maxid then maxid = r.id end end   -- disabled regions included
  for _, r in ipairs(enabled) do
    local t = targets[r.key]
    if t >= DISABLED_BASE then
      status = string.format("Too many regions or nesting too deep: an ID would reach %d or more (reserved for disabled regions). Nothing was changed.", DISABLED_BASE)
      return
    end
    if seen[t] then
      status = string.format("Conflict: two regions would get ID %d (more than 99 nested regions inside one parent). Nothing was changed.", t)
      return
    end
    seen[t] = true
    if t > maxid then maxid = t end
    if r.id > maxid then maxid = r.id end
  end
  local base = maxid + 10000          -- IDs temporaires pour éviter les doublons
  local cache, fails = {}, 0

  reaper.Undo_BeginBlock()
  reaper.PreventUIRefresh(1)
  for i, r in ipairs(enabled) do
    if not set_region_id(r.key, base + i, cache) then fails = fails + 1 end
  end
  for _, r in ipairs(enabled) do
    if not set_region_id(r.key, targets[r.key], cache) then fails = fails + 1 end
  end
  reaper.PreventUIRefresh(-1)
  reaper.UpdateTimeline()
  reaper.UpdateArrange()
  reaper.Undo_EndBlock("Reorder region IDs", -1)

  sync(true)
  if fails == 0 then
    status = string.format("IDs reassigned: %d region(s), including %d nested.", #enabled, nnested)
    if #list > #enabled then
      status = status .. string.format(" %d disabled region(s) skipped.", #list - #enabled)
    end
  else
    status = string.format("Finished with %d error(s): please check the IDs in the project.", fails)
  end
end

local function reset_order()
  table.sort(list, function(a, b) return a.id < b.id end)
  dirty = true
  status = "Order reset to the current IDs."
end

-- Équivalent de "SWS/S&M: Go to/time-select region N (obeys smooth seek)".
-- startPlay = true (double-clic) : lance aussi la lecture si le transport est à l'arrêt.
local function goto_region(r, startPlay)
  reaper.GetSet_LoopTimeRange(true, false, r.pos, r.rgnend, false)   -- time-select
  local playing = (reaper.GetPlayState() & 1) == 1
  if playing then
    ENG.pending = { key = r.key, pos = r.pos, rend = r.rgnend, t = reaper.time_precise() }
    if reaper.GoToRegion then reaper.GoToRegion(0, r.id, false) end  -- smooth seek (réglages de REAPER)
  else
    ENG.cd = nil                                                       -- another song chosen: no automatic restart
    reaper.SetEditCurPos(r.pos, true, false)
    if startPlay then reaper.OnPlayButton() end
  end
end

-- Alt+clic : désactive une région (ID = DISABLED_BASE + ancien ID) ou la réactive.
local function toggle_disabled(r)
  local used = {}
  for _, x in ipairs(list) do if x ~= r then used[x.id] = true end end

  local wasDisabled = r.disabled
  local newid
  if wasDisabled then
    local orig = r.id - DISABLED_BASE            -- ancien ID, s'il est encore libre
    if orig >= 1 and orig < DISABLED_BASE and not used[orig] then
      newid = orig
    else
      newid = 1
      while used[newid] do newid = newid + 1 end
    end
  else
    newid = DISABLED_BASE + math.max(r.id, 0)
    while used[newid] do newid = newid + 1 end
  end

  reaper.Undo_BeginBlock()
  local ok = set_region_id(r.key, newid, {})
  reaper.UpdateTimeline()
  reaper.UpdateArrange()
  reaper.Undo_EndBlock(wasDisabled and "Enable region" or "Disable region", -1)

  selected[r.key] = nil
  sync(true)
  local name = (r.name ~= "") and r.name or "(unnamed)"
  if not ok then
    status = "Failed: region '" .. name .. "' could not be modified."
  elseif wasDisabled then
    status = string.format("Region '%s' enabled (temporary ID %d). Click 'Apply IDs'.", name, newid)
  else
    status = string.format("Region '%s' disabled: excluded from numbering and durations.", name)
  end
end

local function save_set(name, force)
  name = trim(name or "")
  if name == "" then status = "Enter a name for the set before saving it."; return end
  if #list == 0 then status = "No region to save."; return end

  local existing
  for _, s in ipairs(sets) do
    if s.name:lower() == name:lower() then existing = s end
  end
  local setid
  if existing then
    if not force then
      local ans = reaper.MB("A set named '" .. existing.name .. "' already exists.\nReplace it?", TITLE, 4)
      if ans ~= 6 then return end
    end
    setid = existing.id
  else
    local maxn = 0
    for _, s in ipairs(sets) do if s.num > maxn then maxn = s.num end end
    setid = "S" .. (maxn + 1)
  end

  local entries = {}
  for _, r in ipairs(list) do
    entries[#entries + 1] = { key = r.key, pos = r.pos, rgnend = r.rgnend, color = r.color, name = r.name,
                              ea = end_str(get_end(r.key)), lp = get_loop(r.key), off = r.disabled and true or false }
  end
  write_set(setid, name, entries)
  reaper.MarkProjectDirty(0)
  load_sets()
  for _, s in ipairs(sets) do if s.name == name then selSetId = s.id end end
  local act = 0
  for _, e in ipairs(entries) do if not e.off then act = act + 1 end end
  status = string.format("Set '%s' saved (%d active regions, %d disabled).", name, act, #entries - act)
end

-- Associe chaque entrée du set à une région existante : même GUID, sinon même position/fin.
local function match_entries(set)
  local byKey = {}
  for _, r in ipairs(list) do byKey[r.key] = r end
  local found, used = {}, {}
  for i, e in ipairs(set.entries) do
    local r = byKey[e.key]
    if r and not used[r.key] then found[i] = r; used[r.key] = true end
  end
  for i, e in ipairs(set.entries) do
    if not found[i] and e.pos then
      for _, x in ipairs(list) do
        if not used[x.key] and math.abs(x.pos - e.pos) < 1e-6 and math.abs(x.rgnend - e.rgnend) < 1e-6 then
          found[i] = x; used[x.key] = true
          break
        end
      end
    end
  end
  return found
end

local function load_set(set)
  local found = match_entries(set)

  -- Régions du set qui n'existent plus dans le projet : on les recrée (nom, position, fin, couleur)
  local toCreate = {}
  for i, e in ipairs(set.entries) do
    if not found[i] and e.pos then toCreate[#toCreate + 1] = e end
  end
  local recreated = 0
  if #toCreate > 0 then
    reaper.Undo_BeginBlock()
    reaper.PreventUIRefresh(1)
    for _, e in ipairs(toCreate) do
      local idx = reaper.AddProjectMarker2(0, true, e.pos, e.rgnend, e.name or "", -1, e.color or 0)
      if idx and idx >= 0 then recreated = recreated + 1 end
    end
    reaper.PreventUIRefresh(-1)
    reaper.UpdateTimeline()
    reaper.UpdateArrange()
    reaper.Undo_EndBlock("Restore regions from set", -1)
    sync(true)
    found = match_entries(set)
  end

  -- Une région recréée a un nouveau GUID : on met à jour les clés dans tous les sets du projet
  local remap, nremap = {}, 0
  for i, e in ipairs(set.entries) do
    local r = found[i]
    if r and r.key ~= e.key then remap[e.key] = r.key; nremap = nremap + 1 end
  end
  -- "At end" settings of the set (sets saved before version 1.17 have none: current settings are kept)
  for i, e in ipairs(set.entries) do
    local r = found[i]
    if r and e.hasEnd then
      local a, s = parse_end(e.ea)
      set_end(r.key, a, s)
      set_loop(r.key, e.lp)
    end
  end
  if nremap > 0 then
    for _, s in ipairs(sets) do
      local changed = false
      for _, e in ipairs(s.entries) do
        if remap[e.key] then e.key = remap[e.key]; changed = true end
      end
      if changed then write_set(s.id, s.name, s.entries) end
    end
    reaper.MarkProjectDirty(0)
  end

  -- Enabled / disabled state of the set (sets saved before version 1.18 have none: current state is kept)
  local toggled, oldSets, newOff = 0, 0, 0
  local want = {}
  local inSet, hasState = {}, false
  for i, e in ipairs(set.entries) do
    local r = found[i]
    if r then
      inSet[r.key] = true
      if e.off == nil then oldSets = oldSets + 1
      else
        hasState = true
        if e.off ~= r.disabled then want[#want + 1] = { key = r.key, id = r.id, off = e.off } end
      end
    end
  end
  -- Regions added to the project after the set was saved are not part of it: they are disabled
  -- (only for sets that remember the state of their regions, i.e. saved with version 1.18 or later)
  if hasState then
    for _, r in ipairs(list) do
      if not inSet[r.key] and not r.disabled then
        want[#want + 1] = { key = r.key, id = r.id, off = true }
        newOff = newOff + 1
      end
    end
  end
  if #want > 0 then
    local usedId = {}
    for _, x in ipairs(list) do usedId[x.id] = true end
    reaper.Undo_BeginBlock()
    reaper.PreventUIRefresh(1)
    local cache = {}
    for _, w in ipairs(want) do
      usedId[w.id] = nil
      local newid
      if w.off then
        newid = DISABLED_BASE + math.max(w.id, 0)
        while usedId[newid] do newid = newid + 1 end
      else
        local orig = w.id - DISABLED_BASE
        if orig >= 1 and orig < DISABLED_BASE and not usedId[orig] then newid = orig
        else newid = 1; while usedId[newid] do newid = newid + 1 end end
      end
      usedId[newid] = true
      if set_region_id(w.key, newid, cache) then toggled = toggled + 1 end
    end
    reaper.PreventUIRefresh(-1)
    reaper.UpdateTimeline()
    reaper.UpdateArrange()
    reaper.Undo_EndBlock("Load set: enable / disable regions", -1)
    sync(true)
    found = match_entries(set)
    for k in pairs(selected) do selected[k] = nil end
  end

  local newlist, used = {}, {}
  local missing = 0
  for i in ipairs(set.entries) do
    local r = found[i]
    if r then newlist[#newlist + 1] = r; used[r.key] = true else missing = missing + 1 end
  end
  local extra = 0
  for _, r in ipairs(list) do
    if not used[r.key] then newlist[#newlist + 1] = r; extra = extra + 1 end
  end
  list = newlist
  dirty = true

  local msg = string.format("Set '%s' loaded.", set.name)
  if recreated > 0 then msg = msg .. string.format(" %d deleted region(s) restored.", recreated) end
  if missing > 0 then
    msg = msg .. string.format(" %d region(s) of the set not found and not restorable (set saved by an older version: save it again).", missing)
  end
  if extra > 0 then msg = msg .. string.format(" %d region(s) not in the set placed at the end.", extra) end
  if toggled > 0 then msg = msg .. string.format(" %d region(s) enabled / disabled as in the set.", toggled) end
  if newOff > 0 then msg = msg .. string.format(" %d region(s) added after the set was saved: disabled.", newOff) end
  if oldSets > 0 then msg = msg .. " This set does not remember which regions are disabled yet: save it again." end
  status = msg

  if applyOnLoad then
    apply_ids()
    status = msg .. " IDs applied."
  else
    status = msg .. " Click 'Apply IDs'."
  end
end

local function delete_set(set, force)
  if not force then
    local ans = reaper.MB("Delete set '" .. set.name .. "'?", TITLE, 4)
    if ans ~= 6 then return end
  end
  delete_set_keys(set.id)
  reaper.MarkProjectDirty(0)
  load_sets()
  status = "Set '" .. set.name .. "' deleted."
end

local function default_export_path()
  local _, projfn = reaper.EnumProjects(-1)
  local dir, base
  if projfn and projfn ~= "" then
    dir  = projfn:match("^(.*)[/\\][^/\\]*$")
    base = projfn:match("([^/\\]+)%.[Rr][Pp][Pp]$") or "projet"
  end
  if not dir then dir = reaper.GetResourcePath(); base = "projet" end
  return dir, base .. "_regions.txt"
end

------------------------------------------------------------------------
-- Songs (enabled top-level regions, in list order) and set duration
------------------------------------------------------------------------
local function songs()
  if dirty then rebuild() end
  local out = {}
  for _, t in ipairs(tops) do if not t.disabled then out[#out + 1] = t end end
  return out
end

-- Song that follows `t` in the list (nil = t is the last song)
local function next_song(t)
  local s = songs()
  for i, x in ipairs(s) do
    if x == t or x.key == t.key then return s[i + 1] end
  end
end

local function end_label(a, s)
  if a == "P" then return string.format("Pause %d s", s) end
  return a == "C" and "Continue" or "Stop"
end
local function loop_label(n)
  if n == nil then return "" end
  return n == 0 and "Loop (until released)" or string.format("Loop %dx", n)
end

-- full = songs + pauses + extra loop turns ; base = songs only ; inf = an endless loop is set
local function set_totals()
  local s = songs()
  local base, pauses, extra, inf = 0, 0, 0, false
  for i, t in ipairs(s) do
    base = base + t.dur
    local a, sec = get_end(t.key)
    if a == "P" and i < #s then pauses = pauses + sec end
  end
  for _, row in ipairs(rows) do
    local r = row.r
    if row.depth > 0 and not r.disabled then
      local n = get_loop(r.key)
      if n == 0 then inf = true
      elseif n and n > 1 then
        local mult, p = 1, r.parent                      -- turns of looped parents repeat this loop too
        while p do
          local pn = get_loop(p.key)
          if pn and pn > 1 then mult = mult * pn end
          p = p.parent
        end
        extra = extra + (n - 1) * r.dur * mult
      end
    end
  end
  return base + pauses + extra, base, inf, pauses, extra
end

local function export_txt()
  if #list == 0 then status = "No region to export."; return end
  local dir, fname = default_export_path()
  local path
  if reaper.JS_Dialog_BrowseForSaveFile then
    local rv, fn = reaper.JS_Dialog_BrowseForSaveFile(
      "Export region list", dir, fname,
      "Text files (*.txt)\0*.txt\0All files (*.*)\0*.*\0\0")
    if rv ~= 1 or not fn or fn == "" then status = "Export cancelled."; return end
    path = fn
    if not path:match("%.[^/\\%.]+$") then path = path .. ".txt" end
  else
    path = dir .. package.config:sub(1, 1) .. fname
  end

  local f, err = io.open(path, "w")
  if not f then status = "Export failed: " .. tostring(err); return end
  if dirty then rebuild() end
  local total, totalAll = 0, 0
  local sl = songs()
  local last = sl[#sl]
  f:write("ID\tName\tAt end\tDuration\n")
  for _, row in ipairs(rows) do
    local r = row.r
    local nm = (r.name:gsub("[\t\r\n]", " "))
    local cm = ""
    if not r.disabled then
      if row.depth == 0 then cm = (r == last) and "Stop (last song)" or end_label(get_end(r.key))
      else cm = loop_label(get_loop(r.key)) end
    end
    if r.disabled then
      f:write(string.format("-\t%s [disabled]\t%s\t%s\n", nm, cm, fmt_time(r.dur)))
    else
      totalAll = totalAll + r.dur
      if row.depth == 0 then total = total + r.dur end
      f:write(string.format("%d\t%s%s\t%s\t%s\n", r.id, string.rep("  ", row.depth), nm, cm, fmt_time(r.dur)))
    end
  end
  local full, _, inf = set_totals()
  f:write(string.format("\tTOTAL with pauses and loops (%d songs)\t\t%s%s\n", activeTops, fmt_time(full),
    inf and " + endless loop(s)" or ""))
  f:write(string.format("\tSongs only (%d)\t\t%s\n", activeTops, fmt_time(total)))
  if nestedCount > 0 then
    f:write(string.format("\tRaw sum, nested regions included (%d)\t\t%s\n", #list - disabledCount, fmt_time(totalAll)))
  end
  if disabledCount > 0 then
    f:write(string.format("\t(%d disabled region(s) excluded from totals)\t\t\n", disabledCount))
  end
  f:close()
  status = "List exported: " .. path
end

------------------------------------------------------------------------
-- Interface
------------------------------------------------------------------------
local function handle_click(r)
  local mods  = ImGui.GetKeyMods(ctx)
  local ctrl  = (mods & (ImGui.Mod_Ctrl | ImGui.Mod_Super)) ~= 0
  local shift = (mods & ImGui.Mod_Shift) ~= 0
  if shift and lastClickedKey then
    local a, b
    for j, x in ipairs(rows) do
      if x.r.key == lastClickedKey then a = j end
      if x.r.key == r.key then b = j end
    end
    if a and b then
      if a > b then a, b = b, a end
      if not ctrl then selected = {} end
      for j = a, b do
        if not rows[j].r.disabled then selected[rows[j].r.key] = true end
      end
    end
  elseif ctrl then
    selected[r.key] = (not selected[r.key]) or nil
    lastClickedKey = r.key
  else
    selected = {}
    selected[r.key] = true
    lastClickedKey = r.key
  end
end

-- Texte barré (ReaImGui n'a pas de style "barré" : on trace une ligne par-dessus)
local function text_strike(label, color)
  local x, y = ImGui.GetCursorScreenPos(ctx)
  local w, h = ImGui.CalcTextSize(ctx, label)
  ImGui.TextColored(ctx, color, label)
  local dl = ImGui.GetWindowDrawList(ctx)
  ImGui.DrawList_AddLine(dl, x, y + h * 0.5, x + w, y + h * 0.5, color, 1.5)
end

-- Nom d'une région selon son état :
--   désactivée : rouge barré | en lecture : jaune + grand | couverte par la sélection : vert + italique
local function draw_name(r, isPlaying, inSel)
  local label = (r.name == "") and "(unnamed)" or r.name
  local nch = #r.children
  if nch > 0 then
    label = string.format("%s  (%d nested)", label, nch)
  end

  if r.disabled then
    text_strike(label, COL_RED)
    return
  end

  local color
  if isPlaying then color = COL_YELLOW
  elseif inSel then color = COL_SELGREEN
  elseif nch > 0 then color = COL_BLUE
  elseif r.name == "" then color = ImGui.GetStyleColor(ctx, ImGui.Col_TextDisabled) end

  local f
  if isPlaying then f = inSel and fontBigIt or fontBig
  else f = inSel and fontIt or font end

  ImGui.PushFont(ctx, f)
  if color then ImGui.TextColored(ctx, color, label) else ImGui.Text(ctx, label) end
  ImGui.PopFont(ctx)
end

-- Previous / Next region (by ID, wrapping around). dir = 1 : next, dir = -1 : previous.
-- Disabled regions are skipped. If the edit cursor is not inside a region, falls back to the
-- SWS "select next/previous marker or region" action.
local function go_relative(dir)
  local cursor_pos = reaper.GetCursorPosition()
  local regions = {}
  local all = {}
  for _, r in ipairs(read_regions()) do
    if not r.disabled then all[#all + 1] = r end
  end
  for _, b in ipairs(all) do                    -- songs only: a region contained in another one is nested
    local nested = false
    for _, a in ipairs(all) do
      if a ~= b and contains(a, b) then nested = true; break end
    end
    if not nested then regions[#regions + 1] = b end
  end
  table.sort(regions, function(a, b) return a.id < b.id end)

  local current
  for _, r in ipairs(regions) do
    if cursor_pos >= r.pos and cursor_pos <= r.rgnend then current = r; break end
  end

  if current then
    local target
    if dir > 0 then
      for _, r in ipairs(regions) do
        if r.id > current.id then target = r; break end
      end
      target = target or regions[1]                 -- wrap to the first region
    else
      for i = #regions, 1, -1 do
        if regions[i].id < current.id then target = regions[i]; break end
      end
      target = target or regions[#regions]          -- wrap to the last region
    end
    if (reaper.GetPlayState() & 1) == 1 then
      ENG.pending = { key = target.key, pos = target.pos, rend = target.rgnend, t = reaper.time_precise() }
    else
      ENG.cd = nil
    end
    reaper.SetEditCurPos(target.pos, true, true)
    reaper.GetSet_LoopTimeRange(true, false, target.pos, target.rgnend, false)
  else
    local cmd = reaper.NamedCommandLookup(dir > 0 and "_SWS_SELNEXTMORR" or "_SWS_SELPREVMORR")
    if cmd ~= 0 then
      reaper.Main_OnCommand(cmd, 0)
    else
      status = "Cursor is not inside a region and the SWS action was not found."
    end
  end
end

-- Finds a native REAPER action by its (English) name; falls back to a known ID.
-- The resolved name is shown in the button tooltip so you can check it is the right action.
local function find_action(exactName, fallback)
  if reaper.kbd_getTextFromCmd and reaper.SectionFromUniqueID then
    local sec = reaper.SectionFromUniqueID(0)
    for id = 40000, 42500 do
      local name = reaper.kbd_getTextFromCmd(id, sec)
      if name and name:lower() == exactName then return id, name end
    end
    return fallback, reaper.kbd_getTextFromCmd(fallback, sec) or ""
  end
  return fallback, ""
end

local cmdMetro,   nameMetro   = find_action("options: toggle metronome", 40364)

-- Native toggle actions with fixed IDs
-- 41834 = Transport: Toggle stop playback at end of loop if repeat is disabled.
-- No longer a button: the engine switches it on or off for each song (Stop / Pause = on, Continue = off).
local cmdAutoStop = 41834
local cmdSmooth   = 40390     -- Options: Toggle smooth seek
local function action_name(id)
  if reaper.kbd_getTextFromCmd and reaper.SectionFromUniqueID then
    return reaper.kbd_getTextFromCmd(id, reaper.SectionFromUniqueID(0)) or ""
  end
  return ""
end
local nameSmooth = action_name(cmdSmooth)

-- External synchronization (button "External Synchronization")
-- Option 40620: Toggle external timecode synchronization (configured with Reaback Set up).
-- When the button is lit: stopped or paused = external sync ON (waits for the signal);
-- 5 seconds after playback starts, external sync is switched OFF until the next pause or stop,
-- where it is switched back ON at once.
local cmdExtSync    = 40620
local nameExtSync   = action_name(cmdExtSync)
local EXT_DELAY     = 5.0        -- seconds of playback before the external sync is released
local extAuto       = reaper.GetExtState("REABACK_settings", "extsync") == "1"
local extPlayT      = nil        -- time when the current playback started
local extReleased   = false      -- release already done for this playback

local function extsync_set(want)         -- want: true = on, false = off (only acts when needed)
  local on = reaper.GetToggleCommandState(cmdExtSync) == 1
  if on ~= want then reaper.Main_OnCommand(cmdExtSync, 0) end
end

local function extsync_tick()
  if not extAuto then return end
  local playing = (reaper.GetPlayState() & 1) == 1
  if playing then
    local now = reaper.time_precise()
    if not extPlayT then extPlayT = now; extReleased = false end
    if not extReleased and now - extPlayT >= EXT_DELAY then
      extsync_set(false)
      extReleased = true
    end
  else
    extPlayT, extReleased = nil, false
    extsync_set(true)                    -- stop or pause: external sync on, instantly
  end
end

local function extsync_toggle()
  extAuto = not extAuto
  reaper.SetExtState("REABACK_settings", "extsync", extAuto and "1" or "0", true)
  extPlayT, extReleased = nil, false
  if extAuto then
    extsync_tick()
  else
    extsync_set(false)                   -- button off: back to the normal transport
  end
end

-- SWS/AW: Toggle count-in before playback (needs the SWS extension; 0 if not found)
local cmdCountIn  = reaper.NamedCommandLookup("_SWS_AWCOUNTPLAYTOG")
local nameCountIn = action_name(cmdCountIn)

-- Stop: while playing run action 40328, otherwise move the edit cursor to the start of the time selection
local function stop_action()
  if ENG.cd then                         -- during a pause countdown: Stop cancels the automatic restart
    ENG.cd = nil
    status = "Automatic restart cancelled."
    return
  end
  if (reaper.GetPlayState() & 1) == 1 then
    reaper.Main_OnCommand(40328, 0)
  else
    local ts_s, ts_e = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
    if ts_e > ts_s then
      reaper.SetEditCurPos(ts_s, true, false)
    else
      status = "No time selection."
    end
  end
end

-- Play/Stop:
--   playing + loop on  -> loop off, time selection moved to the parent (top-level) region under the play cursor
--   playing + loop off -> same as Stop
--   not playing        -> play
-- Parent (top-level, enabled) region containing pos, or nil
local function parent_at(pos)
  if dirty then rebuild() end
  for _, t in ipairs(tops) do
    if not t.disabled and pos >= t.pos and pos < t.rgnend then return t end
  end
end

-- Time-selects the parent region at pos (only when repeat is off, so a Live loop is never broken)
local function select_parent_at(pos)
  if reaper.GetSetRepeat(-1) == 1 then return end
  local t = parent_at(pos)
  if not t then return end
  local ts_s, ts_e = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
  if math.abs(ts_s - t.pos) > EPS or math.abs(ts_e - t.rgnend) > EPS then
    reaper.GetSet_LoopTimeRange(true, false, t.pos, t.rgnend, false)
  end
end

-- Playback start watcher (any source: this window, space bar, web remote, standalone actions...).
-- From stop: the song at the edit cursor (where playback starts; also correct with a count-in / pre-roll),
-- else the one under the play position. From pause: the song under the play position.
local lastPlayState = reaper.GetPlayState()
local function playstart_tick()
  local st = reaper.GetPlayState()
  local wasPlaying = (lastPlayState & 1) == 1
  local wasPaused  = (lastPlayState & 2) == 2
  if (st & 1) == 1 and not wasPlaying then
    local playpos = reaper.GetPlayPosition()
    if wasPaused then
      select_parent_at(playpos)
    else
      local cur = reaper.GetCursorPosition()
      if parent_at(cur) then select_parent_at(cur) else select_parent_at(playpos) end
    end
  end
  lastPlayState = st
end

local function playstop_action()
  if (reaper.GetPlayState() & 1) == 0 then
    select_parent_at(((reaper.GetPlayState() & 2) == 2) and reaper.GetPlayPosition() or reaper.GetCursorPosition())
    reaper.OnPlayButton()
  elseif reaper.GetSetRepeat(-1) == 1 then
    reaper.GetSetRepeat(0)
    if dirty then rebuild() end
    local pos = reaper.GetPlayPosition()
    for _, t in ipairs(tops) do
      if not t.disabled and pos >= t.pos and pos < t.rgnend then
        reaper.GetSet_LoopTimeRange(true, false, t.pos, t.rgnend, false)
        break
      end
    end
  else
    stop_action()
  end
end

-- Live loop:
--   loop off -> loop on, time selection on the nested (child) region at the current position
--               (play position while playing, else edit cursor); the parent region if there is no child
--   loop on  -> loop off, time selection back on the parent region
local function liveloop_action()
  if dirty then rebuild() end
  local playing = (reaper.GetPlayState() & 1) == 1
  local pos = playing and reaper.GetPlayPosition() or reaper.GetCursorPosition()
  local mother, child
  for _, r in ipairs(list) do
    if not r.disabled and pos >= r.pos and pos < r.rgnend then
      if r.parent then
        if not child or (r.rgnend - r.pos) < (child.rgnend - child.pos) then child = r end
      elseif not mother then
        mother = r
      end
    end
  end
  if not mother then status = "Live loop: no song at the current position."; return end
  if reaper.GetSetRepeat(-1) == 1 then
    reaper.GetSetRepeat(0)
    reaper.GetSet_LoopTimeRange(true, false, mother.pos, mother.rgnend, false)
  else
    local t = child or mother
    reaper.GetSet_LoopTimeRange(true, false, t.pos, t.rgnend, false)
    reaper.GetSetRepeat(1)
  end
end

------------------------------------------------------------------------
-- Playback engine
--   * end of a song: Stop / Pause N s / Continue ("At end" column; the last song always stops).
--     Stop and Pause use REAPER's "stop at end of loop" option (41834) on the song's time selection,
--     so playback stops exactly at the end of the region; Continue switches it off and, when the
--     next song is not right after, queues a smooth seek to it (or seeks at the end if smooth seek is off).
--   * after a Stop / Pause: edit cursor on the next song; Pause then counts down and starts playback.
--   * nested regions with "Loop": looped automatically when the play position enters them, until
--     released by hand (Live loop, Play/Stop) or after the chosen number of turns.
------------------------------------------------------------------------
local SIG = "REABACK_REMOTE"                        -- signals of the standalone actions (Launch now, Stop)
local sigLaunch = reaper.GetExtState(SIG, "launch")
local sigCancel = reaper.GetExtState(SIG, "cancel")
local autoStopSaved = nil                           -- state of option 41834 before REABACK took it over

local function find_key(key)
  for _, r in ipairs(list) do if r.key == key then return r end end
end

local function autostop_set(want)
  local on = reaper.GetToggleCommandState(cmdAutoStop) == 1
  if autoStopSaved == nil then autoStopSaved = on end
  if on ~= want then reaper.Main_OnCommand(cmdAutoStop, 0) end
end

local function set_repeat(on)
  reaper.GetSetRepeat(on and 1 or 0)
  ENG.lastRep = on
end

local function select_range(r)
  if not r then return end
  local a, b = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
  if math.abs(a - r.pos) > 1e-4 or math.abs(b - r.rgnend) > 1e-4 then
    reaper.GetSet_LoopTimeRange(true, false, r.pos, r.rgnend, false)
  end
end

-- Innermost nested region set to Loop at pos (released ones skipped)
local function looped_at(pos)
  local best
  for _, r in ipairs(list) do
    if r.parent and not r.disabled and loops[r.key] ~= nil and not ENG.released[r.key]
       and pos >= r.pos - EPS and pos < r.rgnend - 0.01 then
      if not best or r.dur < best.dur then best = r end
    end
  end
  return best
end

local function release_all_at(pos)
  for _, r in ipairs(list) do
    if r.parent and loops[r.key] ~= nil and pos >= r.pos - EPS and pos < r.rgnend then ENG.released[r.key] = true end
  end
end

local function outside(r, pos) return pos < r.pos - 0.05 or pos > r.rgnend + 0.05 end

local function loops_tick(pos, rep)
  -- forget the turns / releases of the regions the play position has left
  for _, t in ipairs({ ENG.released, ENG.wraps }) do
    for k in pairs(t) do
      local r = find_key(k)
      if not r or outside(r, pos) then t[k] = nil end
    end
  end
  -- repeat switched off by someone else (Live loop, Play/Stop, REAPER's button): the loops are let go
  if ENG.lastRep == true and not rep then
    release_all_at(pos)
    ENG.engaged = nil
    return
  end

  if ENG.engaged then
    local e = find_key(ENG.engaged)
    if not e or not rep then ENG.engaged = nil; return end
    if outside(e, pos) then                      -- moved elsewhere (Next, click on another region...)
      ENG.engaged = nil
      set_repeat(false)
      select_range(parent_at(pos))
      return
    end
    if ENG.lastPos and pos < ENG.lastPos - 0.05 then ENG.wraps[e.key] = (ENG.wraps[e.key] or 0) + 1 end
    local inner = looped_at(pos)
    if inner and inner ~= e and inner.pos >= e.pos - EPS and inner.rgnend <= e.rgnend + EPS then
      ENG.engaged = inner.key                    -- a looped region inside this one takes over
      ENG.wraps[inner.key] = ENG.wraps[inner.key] or 0
      select_range(inner)
      return
    end
    local n = loops[e.key]
    if n and n > 1 and (ENG.wraps[e.key] or 0) >= n - 1 then
      ENG.released[e.key] = true                 -- last turn: playback goes on after it
      local outer = looped_at(pos)
      if outer then
        ENG.engaged = outer.key
        ENG.wraps[outer.key] = ENG.wraps[outer.key] or 0
        select_range(outer)
      else
        ENG.engaged = nil
        set_repeat(false)
        select_range(parent_at(pos))
      end
    end
    return
  end

  if rep then return end                         -- a loop set by hand (Live loop) is left alone
  local l = looped_at(pos)
  if l then
    ENG.engaged = l.key
    ENG.wraps[l.key] = ENG.wraps[l.key] or 0
    select_range(l)
    set_repeat(true)
  end
end

local function song_info(t)
  local a, s = get_end(t.key)
  local n = next_song(t)
  if not n then a = "S" end
  return { key = t.key, pos = t.pos, rend = t.rgnend, a = a, s = s, nextKey = n and n.key }
end

-- End of the last nested region that ends before the song: a queued smooth seek must wait until then
local function last_inner_end(t)
  local m = t.pos
  for _, r in ipairs(list) do
    if r.parent and not r.disabled and r.pos >= t.pos - EPS and r.rgnend < t.rgnend - EPS and r.rgnend > m then
      m = r.rgnend
    end
  end
  return m
end

-- Playback stopped at the end of a song set to Stop or Pause (or the last song)
local function song_end(cur)
  local n = cur.nextKey and find_key(cur.nextKey)
  if not n or n.disabled then status = "End of the set."; return end
  reaper.SetEditCurPos(n.pos, true, false)
  select_range(n)
  if cur.a == "P" then
    if extAuto then
      status = "Pause: waiting for the external sync signal."
    else
      ENG.cd = { t0 = reaper.time_precise(), secs = cur.s }
    end
  end
end

-- Launch now: during a pause countdown, starts at once; when stopped, plays the song at the edit cursor
local function launch_now()
  ENG.cd = nil
  if (reaper.GetPlayState() & 1) == 1 then return end
  select_parent_at(((reaper.GetPlayState() & 2) == 2) and reaper.GetPlayPosition() or reaper.GetCursorPosition())
  reaper.OnPlayButton()
end

local function engine_tick()
  if dirty then rebuild() end
  local now = reaper.time_precise()

  local v = reaper.GetExtState(SIG, "launch")
  if v ~= sigLaunch then sigLaunch = v; if v ~= "" then launch_now() end end
  v = reaper.GetExtState(SIG, "cancel")
  if v ~= sigCancel then
    sigCancel = v
    if v ~= "" and ENG.cd then ENG.cd = nil; status = "Automatic restart cancelled." end
  end

  local st = reaper.GetPlayState()
  local playing = (st & 1) == 1
  local rep = reaper.GetSetRepeat(-1) == 1

  -- time selection moved onto another region by someone else (standalone Next / Previous...)
  local ta, tb = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local tsk = string.format("%.4f|%.4f", ta, tb)
  local tsChanged = tsk ~= ENG.lastTs
  ENG.lastTs = tsk

  if not playing then
    if ENG.lastPlaying then                      -- playback has just stopped or paused
      local cur = ENG.cur
      local paused = (st & 2) == 2
      if cur and not paused and not ENG.pending and ENG.lastRep == false and ENG.lastPos
         and ENG.lastPos >= cur.rend - 0.3 and cur.a ~= "C" then
        song_end(cur)
      end
      if ENG.engaged and rep then
        set_repeat(false)
        select_range(parent_at(ENG.lastPos or 0))
      end
      ENG.cur, ENG.pending, ENG.engaged, ENG.contDone = nil, nil, nil, false
      ENG.wraps, ENG.released = {}, {}
    end
    if (st & 2) == 2 then ENG.cd = nil end         -- paused by hand: no automatic restart
    if ENG.cd and now - ENG.cd.t0 >= ENG.cd.secs then launch_now() end
    ENG.lastPlaying, ENG.lastPos, ENG.lastState = false, nil, st
    ENG.lastRep = reaper.GetSetRepeat(-1) == 1
    return
  end

  ENG.cd = nil
  local pos = reaper.GetPlayPosition()

  -- Count-in / pre-roll: playback starts before the edit cursor. Until the play position reaches it,
  -- the song logic waits (otherwise the end of the previous song could be taken for the current song).
  if not ENG.lastPlaying then
    ENG.preroll = ((ENG.lastState or 0) & 2) == 0 and reaper.GetCursorPosition() or nil
  end
  if ENG.preroll then
    if pos < ENG.preroll - 0.02 then
      ENG.lastPlaying, ENG.lastPos, ENG.lastState = true, nil, st
      ENG.lastRep = rep
      return
    end
    ENG.preroll = nil
  end

  loops_tick(pos, rep)
  rep = reaper.GetSetRepeat(-1) == 1

  if tsChanged and not rep and not ENG.pending and tb - ta > EPS and not (pos >= ta and pos < tb) then
    for _, r in ipairs(list) do
      if not r.disabled and math.abs(r.pos - ta) < 1e-4 and math.abs(r.rgnend - tb) < 1e-4 then
        ENG.pending = { key = r.key, pos = r.pos, rend = r.rgnend, t = now }
        break
      end
    end
  end

  local T = parent_at(pos)
  -- region chosen while playing: wait until the play position gets there
  local p = ENG.pending
  if p and ((pos >= p.pos - EPS and pos < p.rend) or now - p.t > 120) then
    ENG.pending, p = nil, nil
    if not rep then select_range(T) end
  end

  local prev = ENG.cur
  if prev and (not T or T.key ~= prev.key) then
    -- the play position has left the song
    local natural = ENG.lastPos and ENG.lastPos >= prev.rend - 0.3 and pos >= prev.rend - 0.01 and pos < prev.rend + 1.5
    if natural and not p and not rep then
      if prev.a ~= "C" then                      -- not stopped by REAPER (loop points elsewhere...): stop now
        reaper.OnStopButton()
        song_end(prev)
        ENG.cur, ENG.lastPlaying, ENG.lastPos, ENG.lastState = nil, false, nil, 0
        return
      end
      local n = prev.nextKey and find_key(prev.nextKey)
      if n and not (T and T.key == n.key) then   -- the jump to the next song was not done: seek now
        ENG.pending = { key = n.key, pos = n.pos, rend = n.rgnend, t = now }
        reaper.SetEditCurPos(n.pos, true, true)
        ENG.cur, ENG.lastPos = nil, pos
        return
      end
    end
    prev = nil
    ENG.contDone = false
  end

  local cur = T and song_info(T) or nil
  ENG.cur = cur
  if cur and not prev and not rep and not ENG.pending then select_range(T) end

  if cur and not rep then
    autostop_set(cur.a ~= "C" and not ENG.pending)
    if cur.a == "C" and not ENG.pending and not ENG.contDone then
      local n = cur.nextKey and find_key(cur.nextKey)
      if n and math.abs(n.pos - cur.rend) > 0.001 and reaper.GoToRegion
         and reaper.GetToggleCommandState(cmdSmooth) == 1 then
        local from = math.max(cur.rend - 2.0, last_inner_end(T))
        if pos >= from and from < cur.rend - 0.05 then
          reaper.GoToRegion(0, n.id, false)      -- smooth seek: jumps right at the end of the song
          ENG.contDone = true
        end
      end
    end
  end

  ENG.lastPlaying, ENG.lastPos, ENG.lastState = true, pos, st
  ENG.lastRep = reaper.GetSetRepeat(-1) == 1
end

-- What comes next, for the window, the phone and the prompter:
--   mode "cd" (pause countdown, secs = seconds left), "S" / "P" / "C" (while playing: end of this song),
--   "end" (last song playing), "ready" (stopped), name = next song (or song at the edit cursor)
local function upnext()
  if ENG.cd then
    local t = parent_at(reaper.GetCursorPosition())
    return "cd", math.max(0, ENG.cd.secs - (reaper.time_precise() - ENG.cd.t0)), t and t.name or ""
  end
  if (reaper.GetPlayState() & 1) == 1 and ENG.cur then
    local n = ENG.cur.nextKey and find_key(ENG.cur.nextKey)
    if not n then return "end", 0, "" end
    return ENG.cur.a, ENG.cur.s, n.name
  end
  local t = parent_at(reaper.GetCursorPosition())
  return "ready", 0, t and t.name or ""
end

-- Horizontal zoom of the arrange view on a region (small margin on both sides)
local function zoom_region(r)
  local pad = (r.rgnend - r.pos) * 0.02
  reaper.GetSet_ArrangeView2(0, true, 0, 0, math.max(0, r.pos - pad), r.rgnend + pad)
  reaper.UpdateArrange()
end

-- Horizontal zoom on the whole project (media items, markers and regions)
local function zoom_all()
  local len = reaper.GetProjectLength(0)
  for _, r in ipairs(list) do if r.rgnend > len then len = r.rgnend end end
  if len <= 0 then return end
  reaper.GetSet_ArrangeView2(0, true, 0, 0, 0, len * 1.02)
  reaper.UpdateArrange()
end

local function push_on_colors()
  ImGui.PushStyleColor(ctx, ImGui.Col_Button,        0x2E9E4FFF)
  ImGui.PushStyleColor(ctx, ImGui.Col_ButtonHovered, 0x3DBF64FF)
  ImGui.PushStyleColor(ctx, ImGui.Col_ButtonActive,  0x58D883FF)
end

-- Button that runs a toggle action and lights up (green) while the action is on
local function toggle_button(label, cmd, name, w, h)
  local found = cmd ~= nil and cmd ~= 0
  local on = found and reaper.GetToggleCommandState(cmd) == 1
  if on then push_on_colors() end
  local clicked = ImGui.Button(ctx, label, w, h)
  if on then ImGui.PopStyleColor(ctx, 3) end
  tip(name ~= "" and name or label)
  if clicked and found then reaper.Main_OnCommand(cmd, 0) end
end

local lastFocusKey = nil     -- song last brought into view in the region list

-- Transport rows:  [Previous] [Play/Stop] [Stop] [Next]
--                  [Metronome] [Count-in] [Zoom all]
-- Play/Stop: see playstop_action (lit while playing)
local function transport_buttons()
  local on = (reaper.GetPlayState() & 1) == 1
  local w = ImGui.GetContentRegionAvail(ctx)
  local spacing = ImGui.GetStyleVar(ctx, ImGui.StyleVar_ItemSpacing)
  local sideW, stopW = 110, 90
  local playW = math.max(80, w - 2 * sideW - stopW - 3 * spacing)

  ImGui.PushFont(ctx, fontBig)

  if ImGui.Button(ctx, "Previous", sideW, 46) then go_relative(-1) end
  tip("Previous region")
  ImGui.SameLine(ctx)

  if on then push_on_colors() end
  if ImGui.Button(ctx, "Play/Stop", playW, 46) then playstop_action() end
  if on then ImGui.PopStyleColor(ctx, 3) end
  ImGui.SameLine(ctx)

  if ImGui.Button(ctx, "Stop", stopW, 46) then stop_action() end
  tip("Stop")
  ImGui.SameLine(ctx)

  if ImGui.Button(ctx, "Next", sideW, 46) then go_relative(1) end
  tip("Next region")

  ImGui.PopFont(ctx)

  local bw = math.max(60, math.floor((w - 5 * spacing) / 6))
  toggle_button("Metronome", cmdMetro, nameMetro, bw, 28)
  ImGui.SameLine(ctx)
  toggle_button("Count-in", cmdCountIn, nameCountIn, bw, 28)
  ImGui.SameLine(ctx)
  toggle_button("Smooth seek", cmdSmooth, nameSmooth, bw, 28)
  ImGui.SameLine(ctx)
  local loopOn = reaper.GetSetRepeat(-1) == 1
  if loopOn then push_on_colors() end
  if ImGui.Button(ctx, "Live loop", bw, 28) then liveloop_action() end
  if loopOn then ImGui.PopStyleColor(ctx, 3) end
  tip("Loop the nested region at the current position (parent if none). Click again: loop off, back to the parent region.")
  ImGui.SameLine(ctx)
  local counting = ENG.cd ~= nil
  if counting then push_on_colors() end
  if ImGui.Button(ctx, "Launch now", bw, 28) then launch_now() end
  if counting then ImGui.PopStyleColor(ctx, 3) end
  tip("During a pause: start the next song at once. When stopped: play the song at the edit cursor.")
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Zoom all", bw, 28) then zoom_all() end
  tip("Zoom on the whole project")
  -- External synchronization (full width)
  local ew = ImGui.GetContentRegionAvail(ctx)
  local extOn = extAuto                       -- state frozen for this frame: the click below changes extAuto
  if extOn then push_on_colors() end
  local label = "External Synchronization"
  if extOn then label = label .. (extReleased and "  (released)" or "  (waiting for signal)") end
  local extClicked = ImGui.Button(ctx, label .. "##extsync", ew, 28)
  if extOn then ImGui.PopStyleColor(ctx, 3) end
  if extClicked and cmdExtSync ~= 0 then extsync_toggle() end
  tip("Stopped or paused: external timecode sync ON (waits for the signal). "
    .. EXT_DELAY .. " s after playback starts: sync OFF until the next pause or stop. Click again to turn the function off. "
    .. (nameExtSync ~= "" and ("Action: " .. nameExtSync) or ""))

  -- What comes next
  local mode, secs, nm = upnext()
  if nm == "" then nm = "(unnamed)" end
  ImGui.PushFont(ctx, fontBig)
  if mode == "cd" then
    ImGui.TextColored(ctx, COL_YELLOW, string.format("Next: %s in %d s", nm, math.ceil(secs)))
  elseif mode == "end" then
    ImGui.TextColored(ctx, COL_ORANGE, "Last song: playback stops at the end")
  elseif mode == "ready" then
    ImGui.TextDisabled(ctx, (parent_at(reaper.GetCursorPosition()) and ("Ready: " .. nm)) or "Ready")
  else
    ImGui.TextColored(ctx, COL_BLUE, string.format("After this song: %s, then %s", end_label(mode, secs), nm))
  end
  ImGui.PopFont(ctx)
end

-- Rename popup (opened by Shift+click on a region)
local renameKey, renameText, renameWantOpen, renameFocus = nil, "", false, false
local function rename_popup()
  if renameWantOpen then
    ImGui.OpenPopup(ctx, "Rename region")
    renameWantOpen = false
  end
  local visible = ImGui.BeginPopupModal(ctx, "Rename region", true, ImGui.WindowFlags_AlwaysAutoResize)
  if visible then
    if renameFocus then ImGui.SetKeyboardFocusHere(ctx); renameFocus = false end
    ImGui.SetNextItemWidth(ctx, 320)
    local _, txt = ImGui.InputText(ctx, "##rename", renameText)
    renameText = txt
    local enter = ImGui.IsKeyPressed(ctx, ImGui.Key_Enter) or ImGui.IsKeyPressed(ctx, ImGui.Key_KeypadEnter)
    local ok = ImGui.Button(ctx, "OK", 100, 0) or enter
    ImGui.SameLine(ctx)
    local cancel = ImGui.Button(ctx, "Cancel", 100, 0) or ImGui.IsKeyPressed(ctx, ImGui.Key_Escape)
    if ok then
      rename_region(renameKey, renameText)
      ImGui.CloseCurrentPopup(ctx)
    elseif cancel then
      ImGui.CloseCurrentPopup(ctx)
    end
    ImGui.EndPopup(ctx)
  end
end

-- "At end" column ----------------------------------------------------------
local END_COL_W = 215

-- Applies a change to this row, or to all the selected rows of the same kind when the row is selected
local function for_rows(r, depth, fn)
  local n = 0
  for _ in pairs(selected) do n = n + 1 end
  if not selected[r.key] or n < 2 then fn(r.key); return end
  for _, row in ipairs(rows) do
    local x = row.r
    if selected[x.key] and not x.disabled and ((row.depth == 0) == (depth == 0)) then fn(x.key) end
  end
end

local LOOP_ITEMS = "Until released\0"
for i = 2, LOOP_MAX do LOOP_ITEMS = LOOP_ITEMS .. i .. " turns\0" end

-- Flag that keeps a combo open after a click on one of its items (name depends on the ReaImGui version)
local KEEP_OPEN_FLAG = 0
for _, name in ipairs({ "SelectableFlags_NoAutoClosePopups", "SelectableFlags_DontClosePopups" }) do
  local ok, v = pcall(function() return ImGui[name] end)
  if ok and type(v) == "number" then KEEP_OPEN_FLAG = v; break end
end

local END_ITEMS = { { "S", "Stop" }, { "P", "Pause" }, { "C", "Continue" } }

-- Compact "At end" cell: one combo per row, the pause length is set inside the combo
local function draw_end_cell_compact(r, depth, isLast)
  if r.disabled then ImGui.TextDisabled(ctx, "-"); return end
  ImGui.SetNextItemWidth(ctx, -1)
  if depth == 0 then
    if isLast then
      ImGui.TextDisabled(ctx, "Stop (last)")
      tip("The last song of the list always stops at the end. Its setting is kept if it moves.")
      return
    end
    local a, sec = get_end(r.key)
    local preview = (a == "P") and string.format("Pause %d s", sec) or (a == "C") and "Continue" or "Stop"
    if ImGui.BeginCombo(ctx, "##end", preview) then
      for _, it in ipairs(END_ITEMS) do
        local flags = (it[1] == "P") and KEEP_OPEN_FLAG or 0
        if ImGui.Selectable(ctx, it[2], a == it[1], flags) and a ~= it[1] then
          local na = it[1]
          for_rows(r, depth, function(k) local _, s0 = get_end(k); set_end(k, na, s0) end)
          a, sec = get_end(r.key)
        end
      end
      if a == "P" then
        ImGui.Separator(ctx)
        ImGui.SetNextItemWidth(ctx, 70)
        local rv2, nv = ImGui.InputInt(ctx, "seconds##sec", sec, 1, 10)
        if rv2 then
          nv = math.max(1, math.min(PAUSE_MAX, nv))
          for_rows(r, depth, function(k) local a0 = get_end(k); if a0 == "P" then set_end(k, "P", nv) end end)
        end
      end
      ImGui.EndCombo(ctx)
    end
    tip("End of this song. Stop: cursor on the next song, press Play. Pause: countdown, then the next song starts (set the seconds in this menu). Continue: straight into the next song.")
  else
    local n = get_loop(r.key)
    local preview = (n == nil) and "No loop" or (n == 0) and "Loop" or string.format("Loop x%d", n)
    if ImGui.BeginCombo(ctx, "##loop", preview) then
      if ImGui.Selectable(ctx, "No loop", n == nil) and n ~= nil then
        for_rows(r, depth, function(k) set_loop(k, nil) end)
      end
      if ImGui.Selectable(ctx, "Until released", n == 0) and n ~= 0 then
        for_rows(r, depth, function(k) set_loop(k, 0) end)
      end
      for i = 2, LOOP_MAX do
        if ImGui.Selectable(ctx, i .. " turns", n == i) and n ~= i then
          for_rows(r, depth, function(k) set_loop(k, i) end)
        end
      end
      ImGui.EndCombo(ctx)
    end
    tip("Loop this region automatically when playback enters it. Until released: loops until you press Live loop or Play/Stop. N turns: plays the region N times, then goes on.")
  end
end

local function draw_end_cell(r, depth, isLast, compact)
  if compact then return draw_end_cell_compact(r, depth, isLast) end
  if r.disabled then ImGui.TextDisabled(ctx, "-"); return end
  if depth == 0 then
    if isLast then
      ImGui.TextDisabled(ctx, "Stop (last song)")
      tip("The last song of the list always stops at the end. Its setting is kept if it moves.")
      return
    end
    local a, sec = get_end(r.key)
    local idx = (a == "P") and 1 or (a == "C") and 2 or 0
    ImGui.SetNextItemWidth(ctx, 96)
    local rv, ni = ImGui.Combo(ctx, "##end", idx, "Stop\0Pause\0Continue\0")
    if rv and ni ~= idx then
      local na = ({ [0] = "S", [1] = "P", [2] = "C" })[ni]
      for_rows(r, depth, function(k) local _, s0 = get_end(k); set_end(k, na, s0) end)
    end
    tip("End of this song. Stop: cursor on the next song, press Play. Pause: countdown, then the next song starts. Continue: straight into the next song.")
    if a == "P" then
      ImGui.SameLine(ctx)
      ImGui.SetNextItemWidth(ctx, 52)
      local rv2, nv = ImGui.InputInt(ctx, "##sec", sec, 0, 0)
      if rv2 then
        nv = math.max(1, math.min(PAUSE_MAX, nv))
        for_rows(r, depth, function(k) local a0 = get_end(k); if a0 == "P" then set_end(k, "P", nv) end end)
      end
      tip("Pause length in seconds")
      ImGui.SameLine(ctx)
      ImGui.Text(ctx, "s")
    end
  else
    local n = get_loop(r.key)
    local rv, on = ImGui.Checkbox(ctx, "Loop##lp", n ~= nil)
    if rv then for_rows(r, depth, function(k) set_loop(k, on and 0 or nil) end) end
    tip("Loop this region automatically when playback enters it. Live loop or Play/Stop releases it.")
    if n ~= nil then
      ImGui.SameLine(ctx)
      ImGui.SetNextItemWidth(ctx, 120)
      local cur = (n == 0) and 0 or (n - 1)
      local rv2, ni = ImGui.Combo(ctx, "##turns", cur, LOOP_ITEMS)
      if rv2 and ni ~= cur then
        local nn = (ni == 0) and 0 or (ni + 1)
        for_rows(r, depth, function(k) if get_loop(k) ~= nil then set_loop(k, nn) end end)
      end
      tip("Until released: loops until you press Live loop or Play/Stop. N turns: plays the region N times, then goes on.")
    end
  end
end

-- Column layout of the region table. Widths are measured with the current font, so they follow the
-- screen scaling (125 %, 150 %...). When the window is narrow, the Name column keeps a minimum width:
-- New ID is shown only while the order is changed, then Duration drops the milliseconds, then
-- "At end" becomes a single compact menu per row.
local function table_layout(avail_w, showNew)
  local padX = ImGui.GetStyleVar(ctx, ImGui.StyleVar_CellPadding)
  local fpX  = ImGui.GetStyleVar(ctx, ImGui.StyleVar_FramePadding)
  local sb   = ImGui.GetStyleVar(ctx, ImGui.StyleVar_ScrollbarSize)
  local function tw(s) return (ImGui.CalcTextSize(ctx, s)) end
  local L = { showNew = showNew, compact = false, shortDur = false }
  L.idW      = math.max(tw("9999"), tw("OFF")) + 4
  L.newW     = math.max(tw("New ID"), tw("9999")) + 4
  L.durFullW = tw("0:00:00.000 +") + 4
  L.durShortW = tw("0:00:00 +") + 4
  L.endFullW = END_COL_W
  L.endCompactW = tw("Pause 600 s") + ImGui.GetFrameHeight(ctx) + fpX * 2 + 4
  local minName = tw("Mmmmmmmmmmmmmm")
  L.ncols = showNew and 5 or 4
  local overhead = L.ncols * padX * 2 + L.ncols + 1 + sb     -- cell padding, borders, scrollbar
  local function name_w(endW, durW)
    return avail_w - overhead - L.idW - endW - durW - (showNew and L.newW or 0)
  end
  L.endW, L.durW = L.endFullW, L.durFullW
  if name_w(L.endW, L.durW) < minName then
    L.shortDur, L.durW = true, L.durShortW
    if name_w(L.endW, L.durW) < minName then
      L.compact, L.endW = true, L.endCompactW
    end
  end
  return L
end

local function setup_columns(L)
  ImGui.TableSetupColumn(ctx, "ID",       ImGui.TableColumnFlags_WidthFixed, L.idW)
  ImGui.TableSetupColumn(ctx, "Name",     ImGui.TableColumnFlags_WidthStretch, 1.0)
  ImGui.TableSetupColumn(ctx, "At end",   ImGui.TableColumnFlags_WidthFixed, L.endW)
  ImGui.TableSetupColumn(ctx, "Duration", ImGui.TableColumnFlags_WidthFixed, L.durW)
  if L.showNew then ImGui.TableSetupColumn(ctx, "New ID", ImGui.TableColumnFlags_WidthFixed, L.newW) end
end

local function draw()
  sync(false)
  if dirty then rebuild() end

  local pending = is_pending()

  -- Barre d'outils -----------------------------------------------------
  transport_buttons()

  if ImGui.Button(ctx, "Apply IDs") then apply_ids() end
  tip("Renumber regions following the list order")
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Reset order") then reset_order() end
  tip("Back to the current IDs order")
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Export .txt") then export_txt() end

  ImGui.PushTextWrapPos(ctx, 0)
  if overflow then
    ImGui.TextColored(ctx, COL_RED, string.format("Warning: some IDs would reach %d or more (a parent numbered 100+ with nested regions, or several nesting levels). 'Apply IDs' will refuse to run.", DISABLED_BASE))
  end
  if pending then
    ImGui.TextColored(ctx, COL_ORANGE, "Order changed: click 'Apply IDs' to write it to the project.")
  else
    ImGui.TextDisabled(ctx, "Click: select. Double-click: play. Shift+click: rename. Ctrl+click: zoom. Alt+click: disable. Drag: reorder.")
  end
  ImGui.PopTextWrapPos(ctx)

  -- Tableau ------------------------------------------------------------
  if dirty then rebuild() end   -- une action de la barre d'outils a pu modifier la liste
  local avail_w, avail_h = ImGui.GetContentRegionAvail(ctx)
  local fh = ImGui.GetFrameHeightWithSpacing(ctx)
  local table_h = math.max(120, avail_h - fh * (8.2 + (nestedCount > 0 and 1 or 0)))
  local songList = songs()
  local lastSong = songList[#songList]

  local tflags = ImGui.TableFlags_Borders | ImGui.TableFlags_RowBg | ImGui.TableFlags_ScrollY
  local move_from, move_to
  local toggle_target, goto_target, play_target, zoom_target, rename_target
  local scrolling = false
  local total, totalAll = 0, 0

  -- Keeps the current song visible: when the song under the play position (or the edit cursor)
  -- changes (Next / Previous, auto advance...) and its row is out of view, the list scrolls to it
  local focusPos = reaper.GetCursorPosition()
  if (reaper.GetPlayState() & 7) ~= 0 then focusPos = reaper.GetPlayPosition() end
  local focusKey
  for _, row in ipairs(rows) do
    local fr = row.r
    if row.depth == 0 and not fr.disabled and focusPos >= fr.pos - EPS and focusPos < fr.rgnend then focusKey = fr.key; break end
  end
  local scrollToKey
  if focusKey and focusKey ~= lastFocusKey then scrollToKey = focusKey end
  if focusKey then lastFocusKey = focusKey end

  -- Position de lecture (lecture / pause / enregistrement) et sélection temporelle
  local curpos
  if (reaper.GetPlayState() & 7) ~= 0 then curpos = reaper.GetPlayPosition() end
  local ts_s, ts_e = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local hasSel = (ts_e - ts_s) > EPS
  ImGui.PushFont(ctx, fontBig)
  local hBig = ImGui.GetTextLineHeight(ctx)      -- hauteur d'une ligne "grande" (surbrillance de la ligne)
  ImGui.PopFont(ctx)

  local L = table_layout(avail_w, pending)
  if ImGui.BeginTable(ctx, "regions", L.ncols, tflags, avail_w, table_h) then
    ImGui.TableSetupScrollFreeze(ctx, 0, 1)
    setup_columns(L)
    ImGui.TableHeadersRow(ctx)

    local overlapFlag = 0                       -- lets the "At end" widgets sit on top of the row's Selectable
    for _, name in ipairs({ "SelectableFlags_AllowOverlap", "SelectableFlags_AllowItemOverlap" }) do
      local ok, v = pcall(function() return ImGui[name] end)
      if ok and type(v) == "number" then overlapFlag = v; break end
    end
    local selFlags = ImGui.SelectableFlags_SpanAllColumns | ImGui.SelectableFlags_AllowDoubleClick | overlapFlag

    for _, row in ipairs(rows) do
      local r = row.r
      if not r.disabled then
        totalAll = totalAll + r.dur
        if row.depth == 0 then total = total + r.dur end
      end
      local isPlaying = (not r.disabled) and curpos ~= nil and curpos >= r.pos and curpos < r.rgnend
      local inSel = (not r.disabled) and hasSel and r.pos >= ts_s - EPS and r.rgnend <= ts_e + EPS

      ImGui.TableNextRow(ctx)
      if row.depth > 0 then ImGui.TableSetBgColor(ctx, ImGui.TableBgTarget_RowBg1, COL_NESTED_BG) end
      ImGui.TableNextColumn(ctx)
      ImGui.PushID(ctx, r.key)

      local idLabel = r.disabled and "OFF" or tostring(r.id)
      local clicked = ImGui.Selectable(ctx, idLabel, selected[r.key] == true, selFlags, 0, isPlaying and hBig or 0)
      if scrollToKey == r.key then
        if not ImGui.IsItemVisible(ctx) then ImGui.SetScrollHereY(ctx, 0.5) end
        scrollToKey = nil
      end
      local dbl = ImGui.IsItemHovered(ctx) and ImGui.IsMouseDoubleClicked(ctx, 0)
      if clicked then
        local mods = ImGui.GetKeyMods(ctx)
        if (mods & ImGui.Mod_Alt) ~= 0 then
          toggle_target = r                         -- Alt+clic : désactiver / réactiver
        elseif (mods & ImGui.Mod_Shift) ~= 0 and (mods & (ImGui.Mod_Ctrl | ImGui.Mod_Super)) == 0 then
          rename_target = r                         -- Shift+click: rename the region
        elseif not r.disabled and (mods & (ImGui.Mod_Ctrl | ImGui.Mod_Super)) ~= 0 then
          zoom_target = r                           -- Ctrl+click: horizontal zoom on the region
        elseif not r.disabled then                  -- a disabled region can be neither selected nor played
          handle_click(r)
          if dbl then
            play_target = r                         -- double-clic : lecture
          elseif (mods & (ImGui.Mod_Ctrl | ImGui.Mod_Shift | ImGui.Mod_Super)) == 0 then
            goto_target = r                         -- clic simple : go to / time-select
          end
        end
      end

      -- Glisser-déposer (doit suivre immédiatement le Selectable ; reste possible pour une région désactivée)
      if row.depth == 0 and ImGui.BeginDragDropSource(ctx, ImGui.DragDropFlags_None) then
        ImGui.SetDragDropPayload(ctx, "REGION_ROW", tostring(row.top))
        ImGui.Text(ctx, string.format("%s  %s", idLabel, r.name))
        ImGui.EndDragDropSource(ctx)
      end
      if ImGui.BeginDragDropTarget(ctx) then
        local ok, payload = ImGui.AcceptDragDropPayload(ctx, "REGION_ROW")
        if ok then move_from, move_to = tonumber(payload), row.top end
        ImGui.EndDragDropTarget(ctx)
      end

      ImGui.TableNextColumn(ctx)
      if row.depth > 0 then ImGui.Indent(ctx, row.depth * 18) end
      draw_name(r, isPlaying, inSel)
      if row.depth > 0 then ImGui.Unindent(ctx, row.depth * 18) end

      ImGui.TableNextColumn(ctx)
      draw_end_cell(r, row.depth, r == lastSong, L.compact)

      ImGui.TableNextColumn(ctx)
      local dtxt = L.shortDur and fmt_time_short(r.dur) or fmt_time(r.dur)
      if r.disabled then ImGui.TextDisabled(ctx, dtxt) else ImGui.Text(ctx, dtxt) end
      if L.shortDur then tip(fmt_time(r.dur)) end
      if L.showNew then
        ImGui.TableNextColumn(ctx)
        if r.disabled then
          ImGui.TextDisabled(ctx, "-")
        else
          local newid = targets[r.key]
          if r.id ~= newid then ImGui.TextColored(ctx, COL_ORANGE, tostring(newid))
          else ImGui.TextDisabled(ctx, tostring(newid)) end
        end
      end

      ImGui.PopID(ctx)
    end

    if #list == 0 then
      ImGui.TableNextRow(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TextDisabled(ctx, "No regions in this project.")
    end

    scrolling = ImGui.GetScrollMaxY(ctx) > 0
    ImGui.EndTable(ctx)
  end

  if move_from and move_to and move_from ~= move_to and tops[move_from] then
    local item = table.remove(tops, move_from)
    table.insert(tops, move_to, item)
    local newlist = {}
    for _, t in ipairs(tops) do newlist[#newlist + 1] = t end            -- principales dans le nouvel ordre
    for _, r in ipairs(list) do if r.parent then newlist[#newlist + 1] = r end end
    list = newlist
    dirty = true
  end

  -- Actions déclenchées par un clic (exécutées après le tableau)
  if toggle_target then
    toggle_disabled(toggle_target)
  elseif play_target then
    goto_region(play_target, true)
  elseif goto_target then
    goto_region(goto_target, false)
  elseif zoom_target then
    zoom_region(zoom_target)
  elseif rename_target then
    renameKey, renameText = rename_target.key, rename_target.name
    renameWantOpen, renameFocus = true, true
  end

  -- Ligne de total (colonnes alignées sur le tableau) ---------------------
  local foot_w = avail_w
  if scrolling then foot_w = foot_w - ImGui.GetStyleVar(ctx, ImGui.StyleVar_ScrollbarSize) end
  local ft = L.shortDur and fmt_time_short or fmt_time
  if ImGui.BeginTable(ctx, "footer", L.ncols, ImGui.TableFlags_Borders, foot_w, 0) then
    setup_columns(L)
    ImGui.TableNextRow(ctx)
    ImGui.TableNextColumn(ctx)
    ImGui.TableNextColumn(ctx)
    local full, _, inf, pauses, extra = set_totals()
    local lbl = string.format("Total (%d songs", activeTops)
    if disabledCount > 0 then
      lbl = lbl .. string.format(", %d disabled", disabledCount)
    end
    lbl = lbl .. ")"
    ImGui.TextColored(ctx, COL_GREEN, lbl)
    ImGui.TableNextColumn(ctx)
    if pauses > 0 or extra > 0 or inf then
      ImGui.TextColored(ctx, COL_GREEN, L.compact and "+ pauses" or "with pauses and loops")
      tip(string.format("Songs %s + pauses %s + extra loop turns %s.%s", fmt_time(total), fmt_time(pauses), fmt_time(extra),
        inf and " A loop 'until released' counts once: the real length can be longer." or ""))
    end
    ImGui.TableNextColumn(ctx)
    ImGui.TextColored(ctx, COL_GREEN, ft(full) .. (inf and " +" or ""))
    if inf then tip("A loop 'until released' counts once: the real length can be longer.") end
    if L.showNew then ImGui.TableNextColumn(ctx) end
    if pauses > 0 or extra > 0 or inf then
      ImGui.TableNextRow(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TextDisabled(ctx, "Songs only")
      ImGui.TableNextColumn(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TextDisabled(ctx, ft(total))
    end
    if nestedCount > 0 then
      ImGui.TableNextRow(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TextDisabled(ctx, string.format("Raw sum (%d regions, nested included)", #list - disabledCount))
      ImGui.TableNextColumn(ctx)
      ImGui.TableNextColumn(ctx)
      ImGui.TextDisabled(ctx, ft(totalAll))
    end
    ImGui.EndTable(ctx)
  end

  -- Region sets --------------------------------------------------------
  ImGui.SeparatorText(ctx, "Region sets")

  ImGui.SetNextItemWidth(ctx, 220)
  local rv, txt = ImGui.InputTextWithHint(ctx, "##newset", "Set name", newSetName)
  if rv then newSetName = txt end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Save set") then save_set(newSetName) end
  tip("Save the current order as a set")

  local cur = current_set()
  ImGui.SetNextItemWidth(ctx, 220)
  if ImGui.BeginCombo(ctx, "##setcombo", cur and cur.name or "- choose a set -") then
    for _, s in ipairs(sets) do
      if ImGui.Selectable(ctx, string.format("%s (%d)##%s", s.name, set_count(s), s.id), s.id == selSetId) then
        selSetId = s.id
        newSetName = s.name
      end
    end
    if #sets == 0 then ImGui.TextDisabled(ctx, "No set in this project") end
    ImGui.EndCombo(ctx)
  end
  ImGui.SameLine(ctx)
  ImGui.BeginDisabled(ctx, cur == nil)
  if ImGui.Button(ctx, "Load") and cur then load_set(cur) end
  ImGui.SameLine(ctx)
  if ImGui.Button(ctx, "Delete set") and cur then delete_set(cur) end
  ImGui.EndDisabled(ctx)

  local changed, v = ImGui.Checkbox(ctx, "Apply IDs immediately when loading a set", applyOnLoad)
  if changed then applyOnLoad = v end

  if status ~= "" then ImGui.TextWrapped(ctx, status) end

  rename_popup()
end

------------------------------------------------------------------------
-- Remote bridge for REABACK.html (REAPER web interface)
-- The script publishes a JSON snapshot of the list in ExtState and executes the commands
-- sent by the page. It works as long as this script is running (the window can be closed
-- only by stopping the script).
------------------------------------------------------------------------
local BRIDGE = "REABACK_REMOTE"
local lastCmd = reaper.GetExtState(BRIDGE, "cmd")    -- ignore a command left over from a previous run
local snapVer, lastSnap, lastBuild, lastHb = os.time(), "", 0, 0
local lastUpnext = ""

local function jstr(v)
  v = tostring(v or "")
  v = v:gsub('[%c"\\]', function(c)
    if c == '"' then return '\\"'
    elseif c == "\\" then return "\\\\"
    elseif c == "\n" then return "\\n"
    elseif c == "\r" then return "\\r"
    elseif c == "\t" then return "\\t" end
    return string.format("\\u%04x", c:byte())
  end)
  return '"' .. v .. '"'
end
local function jnum(n) return string.format("%.6f", n or 0) end
local function jbool(b) return b and "true" or "false" end

local function build_snapshot()
  if dirty then rebuild() end
  local ts_s, ts_e = reaper.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local function tog(cmd)
    if cmd and cmd ~= 0 and reaper.GetToggleCommandState(cmd) == 1 then return 1 end
    return 0
  end

  local o = {}
  o[#o + 1] = '{"v":1,"ts":[' .. jnum(ts_s) .. ',' .. jnum(ts_e) .. ']'
  o[#o + 1] = ',"play":' .. ((reaper.GetPlayState() & 1) == 1 and 1 or 0) .. ',"loop":' .. (reaper.GetSetRepeat(-1) == 1 and 1 or 0) .. ',"metro":' .. tog(cmdMetro) .. ',"count":' .. tog(cmdCountIn)
  o[#o + 1] = ',"ext":' .. (extAuto and (extReleased and 2 or 1) or 0)    -- External Synchronization: 0 off, 1 waiting, 2 released
  o[#o + 1] = ',"cmdMetro":' .. tostring(cmdMetro or 0) .. ',"cmdCount":' .. tostring(cmdCountIn or 0)
  o[#o + 1] = ',"pending":' .. jbool(is_pending()) .. ',"overflow":' .. jbool(overflow)
  o[#o + 1] = ',"tops":' .. activeTops .. ',"nested":' .. nestedCount .. ',"disabled":' .. disabledCount
  o[#o + 1] = ',"applyOnLoad":' .. jbool(applyOnLoad) .. ',"status":' .. jstr(status)

  o[#o + 1] = ',"rows":['
  for i, row in ipairs(rows) do
    local r = row.r
    o[#o + 1] = (i > 1 and "," or "") .. string.format(
      '{"k":%s,"id":%d,"nm":%s,"ea":%s,"lp":%d,"s":%s,"e":%s,"d":%d,"off":%d,"nid":%d,"ch":%d}',
      jstr(r.key), r.id, jstr(r.name), jstr(end_str(get_end(r.key))), get_loop(r.key) or -1,
      jnum(r.pos), jnum(r.rgnend), row.depth, r.disabled and 1 or 0, targets[r.key] or r.id, #r.children)
  end

  o[#o + 1] = '],"sets":['
  for i, st in ipairs(sets) do
    o[#o + 1] = (i > 1 and "," or "") .. string.format('{"id":%s,"nm":%s,"n":%d}', jstr(st.id), jstr(st.name), set_count(st))
  end
  o[#o + 1] = '],"sel":' .. jstr(selSetId or "") .. '}'
  return table.concat(o)
end

local function bridge_publish()
  local now = reaper.time_precise()
  if now - lastHb > 1 then                       -- heartbeat: tells the page the script is alive
    reaper.SetExtState(BRIDGE, "hb", tostring(math.floor(now)), false)
    lastHb = now
  end
  if now - lastBuild < 0.15 then return end
  lastBuild = now
  local mode, secs, nm = upnext()               -- separate key: changes every second during a countdown
  local un = esc(mode) .. "|" .. string.format("%d", math.ceil(secs)) .. "|" .. esc(nm or "")
  if un ~= lastUpnext then
    lastUpnext = un
    reaper.SetExtState(BRIDGE, "upnext", un, false)
  end
  local snap = build_snapshot()
  if snap ~= lastSnap then
    lastSnap = snap
    snapVer = snapVer + 1
    reaper.SetExtState(BRIDGE, "snap", snap, false)
    reaper.SetExtState(BRIDGE, "ver", tostring(snapVer), false)
  end
end

local find_region = find_key
local function find_set(id)
  for _, st in ipairs(sets) do if st.id == id then return st end end
end

-- Moves a top-level region (and its nested regions) up (-1) or down (+1) in the list
local function move_top(key, delta)
  if dirty then rebuild() end
  local i
  for idx, t in ipairs(tops) do if t.key == key then i = idx end end
  local j = i and (i + delta)
  if not i or j < 1 or j > #tops then return end
  tops[i], tops[j] = tops[j], tops[i]
  local newlist = {}
  for _, t in ipairs(tops) do newlist[#newlist + 1] = t end
  for _, r in ipairs(list) do if r.parent then newlist[#newlist + 1] = r end end
  list = newlist
  dirty = true
end

local function handle_remote(op, a1, a2)
  if op == "goto" then
    local r = find_region(a1)
    if r and not r.disabled then goto_region(r, a2 == "1") end
  elseif op == "toggle" then
    local r = find_region(a1)
    if r then toggle_disabled(r) end
  elseif op == "endact" then                     -- a2 = "S" | "P<seconds>" | "C"
    if find_region(a1) then set_end(a1, parse_end(a2)) end
  elseif op == "loop" then                       -- a2 = "" (off) | "0" (until released) | "<turns>"
    if find_region(a1) then set_loop(a1, tonumber(a2 or "")) end
  elseif op == "launch" then
    launch_now()
  elseif op == "rename" then
    if find_region(a1) then rename_region(a1, a2 or "") end
  elseif op == "move" then
    move_top(a1, tonumber(a2) or 0)
  elseif op == "apply" then
    apply_ids()
  elseif op == "reset" then
    reset_order()
  elseif op == "save_set" then
    save_set(a1, true)
  elseif op == "load_set" then
    local st = find_set(a1)
    if st then
      local old = applyOnLoad
      applyOnLoad = (a2 == "1")
      load_set(st)
      applyOnLoad = old
    end
  elseif op == "delete_set" then
    local st = find_set(a1)
    if st then delete_set(st, true) end
  elseif op == "prev" then
    go_relative(-1)
  elseif op == "next" then
    go_relative(1)
  elseif op == "stop" then
    stop_action()
  elseif op == "playstop" then
    playstop_action()
  elseif op == "liveloop" then
    liveloop_action()
  elseif op == "extsync" then
    if cmdExtSync ~= 0 then extsync_toggle() end
  end
end

-- Command format (ExtState "cmd"): seq|op|arg1|arg2, each part percent-encoded
local function bridge_poll()
  local c = reaper.GetExtState(BRIDGE, "cmd")
  if c == "" or c == lastCmd then return end
  lastCmd = c
  local parts = {}
  for p in (c .. "|"):gmatch("([^|]*)|") do parts[#parts + 1] = unesc(p) end
  local ok, err = pcall(handle_remote, parts[2], parts[3], parts[4])
  if not ok then status = "Remote command failed: " .. tostring(err) end
  reaper.SetExtState(BRIDGE, "ack", parts[1] or "", false)   -- acknowledges the command
  lastBuild = 0                                              -- republish the snapshot right away
end

------------------------------------------------------------------------
-- Toolbar toggle states: this window lit while open; the standalone scripts
-- (Play/Stop, Live loop...) kept in sync with the transport while it is open
------------------------------------------------------------------------
local _, _, tg_sec, tg_cmd = reaper.get_action_context()
local function set_toggle(sec, cmd, v)
  if cmd and cmd > 0 and reaper.GetToggleCommandStateEx(sec, cmd) ~= v then
    reaper.SetToggleCommandState(sec, cmd, v)
    reaper.RefreshToolbar2(sec, cmd)
  end
end

local TOGGLE_KEYS = { "PlayStop", "LiveLoop", "Stop", "Next", "Previous", "LaunchNow" }
local toggle_cmds, toggle_t = {}, 0
local function sync_toggles()
  local now = reaper.time_precise()
  if now - toggle_t < 0.2 then return end
  toggle_t = now
  local playing = (reaper.GetPlayState() & 1) == 1
  local looping = reaper.GetSetRepeat(-1) == 1
  for _, key in ipairs(TOGGLE_KEYS) do
    local reg = reaper.GetExtState("REABACK_toggles", key)
    if reg ~= "" then
      local c = toggle_cmds[key]
      if not c or c.reg ~= reg then
        local sec, named = reg:match("^(%-?%d+)|(.+)$")
        c = { reg = reg, sec = tonumber(sec) or 0, cmd = named and reaper.NamedCommandLookup("_" .. named) or 0 }
        toggle_cmds[key] = c
      end
      local v = 0
      if key == "PlayStop" then v = playing and 1 or 0
      elseif key == "LiveLoop" then v = looping and 1 or 0 end
      set_toggle(c.sec, c.cmd, v)
    end
  end
end

set_toggle(tg_sec, tg_cmd, 1)
reaper.atexit(function()
  reaper.SetExtState(BRIDGE, "hb", "", false)
  reaper.SetExtState(BRIDGE, "upnext", "", false)
  if autoStopSaved ~= nil and (reaper.GetToggleCommandState(cmdAutoStop) == 1) ~= autoStopSaved then
    reaper.Main_OnCommand(cmdAutoStop, 0)          -- give back the "stop at end of loop" option as it was
  end
  set_toggle(tg_sec, tg_cmd, 0)
end)

------------------------------------------------------------------------
-- Boucle principale
------------------------------------------------------------------------
sync(true)
load_sets()
load_endsettings()

local function loop()
  sync_toggles()
  extsync_tick()
  sync(false)
  if dirty then rebuild() end
  playstart_tick()
  engine_tick()
  bridge_poll()
  bridge_publish()

  ImGui.SetNextWindowSize(ctx, 640, 640, ImGui.Cond_FirstUseEver)
  ImGui.PushFont(ctx, font)
  local visible, open = ImGui.Begin(ctx, TITLE, true)
  if visible then
    draw()
    ImGui.End(ctx)
  end
  ImGui.PopFont(ctx)
  if open then reaper.defer(loop) end
end

reaper.defer(loop)
