-- @noindex
-- Run at REAPER start by the block that Board Buddy adds to Scripts/__startup.lua.
-- Reopens the Display if it was open when REAPER was closed (option "Reopen the Display").
local dir = debug.getinfo(1, "S").source:match("^@(.*[/\\])")
if not dir or not reaper.file_exists(dir .. "BB_lib.lua") then return end
dofile(dir .. "BB_lib.lua")

reaper.defer(function()
  if BB.get("disp_wanted", "0") == "1" and BB.flag("disp_startup", true)
    and reaper.file_exists(BB.ROOT .. BB.FILES.display) then
    BB.launch("display")
  end
end)
