-- @noindex
-- Board Buddy: switches between the track board and the global board (assign it to a MIDI control or a key in the Actions list).
-- Works only while the Board Buddy window or its Display is open.
local path = ({ reaper.get_action_context() })[2]
dofile(path:match("^(.*[/\\])") .. "BB_lib.lua")
BB.run_slot(path)
