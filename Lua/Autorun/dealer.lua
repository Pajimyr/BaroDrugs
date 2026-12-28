------------------------------------------------------------
-- DEALER: entry point. LuaCs runs this file automatically,
-- it loads the parts from Lua/dealer/ and hands them the config.
------------------------------------------------------------
local modPath = ...
local folder = modPath .. "/Lua/dealer/"

local DEALERS = loadfile(folder .. "config.lua")()

loadfile(folder .. "selling.lua")(DEALERS)
loadfile(folder .. "spawn.lua")(DEALERS)
loadfile(folder .. "icon.lua")(DEALERS, modPath)
