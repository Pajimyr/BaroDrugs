------------------------------------------------------------
-- DEALER: entry point. LuaCs runs this file automatically,
-- it loads the parts from Lua/dealer/ and hands them the config.
------------------------------------------------------------
local modPath = ...
local folder = modPath .. "/Lua/dealer/"

-- LuaCs may run this file a second time with another mod's folder
-- (seen with a submarine package). There is nothing to load there.
if not File.Exists(folder .. "config.lua") then return end

local DEALERS = loadfile(folder .. "config.lua")()

local variants = loadfile(modPath .. "/Lua/utils/variants.lua")()
loadfile(folder .. "selling.lua")(DEALERS, variants)
local CONFIG = loadfile(modPath .. "/Lua/config.lua")()
local levelOdds = loadfile(modPath .. "/Lua/utils/odds.lua")(CONFIG)
local restock = loadfile(folder .. "stock.lua")(CONFIG, variants, levelOdds)
loadfile(folder .. "spawn.lua")(DEALERS, restock)
loadfile(folder .. "icon.lua")(DEALERS, modPath)
