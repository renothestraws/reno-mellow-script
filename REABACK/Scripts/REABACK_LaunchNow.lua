-- REABACK: Launch now
-- Standalone action: bind it to a keyboard shortcut, a MIDI pedal... in REAPER's Action list.
--   during a pause countdown (song set to "Pause" in REABACK): starts the next song at once
--   when stopped: plays the song at the edit cursor (after a "Stop", the cursor is already on the next song)
--   while playing: does nothing
-- The countdown is run by the REABACK window: when the window is closed, this action simply plays.

local function rb_toggle(key, state)
  local _, _, sec, cmd = reaper.get_action_context()
  if not cmd or cmd <= 0 then return end
  local named = reaper.ReverseNamedCommandLookup(cmd)
  if named and named ~= "" then reaper.SetExtState("REABACK_toggles", key, sec .. "|" .. named, true) end
  reaper.SetToggleCommandState(sec, cmd, state)
  reaper.RefreshToolbar2(sec, cmd)
end

local BRIDGE = "REABACK_REMOTE"
local hb = tonumber(reaper.GetExtState(BRIDGE, "hb"))
local windowOpen = hb ~= nil and math.abs(reaper.time_precise() - hb) < 5

if windowOpen then
  reaper.SetExtState(BRIDGE, "launch", tostring(reaper.time_precise()), false)   -- the window does the rest
elseif (reaper.GetPlayState() & 1) == 0 then
  reaper.OnPlayButton()
end

rb_toggle("LaunchNow", 0)   -- momentary action: never lit
