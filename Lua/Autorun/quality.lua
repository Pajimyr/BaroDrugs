------------------------------------------------------------
-- QUALITY: entry point. Two separate values from 1 to 3:
-- cannabis quality (effects) and yield (amount of buds).
------------------------------------------------------------
local modPath = ...
local folder = modPath .. "/Lua/quality/"

-- same guard as in dealer.lua against the duplicate LuaCs run
if not File.Exists(folder .. "config.lua") then return end

local CONFIG = loadfile(folder .. "config.lua")()

loadfile(folder .. "cannabis.lua")(CONFIG)
local getYield, setYield = loadfile(folder .. "yield.lua")(CONFIG)
loadfile(folder .. "plant.lua")(CONFIG, getYield, setYield)
loadfile(folder .. "process.lua")(CONFIG)
loadfile(folder .. "smoking.lua")(CONFIG)
local stars = loadfile(folder .. "tooltip.lua")(CONFIG, getYield)
loadfile(folder .. "decon.lua")(CONFIG, getYield, setYield, stars)
