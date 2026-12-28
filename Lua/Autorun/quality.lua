------------------------------------------------------------
-- QUALITY: entry point. Two separate values from 1 to 3:
-- cannabis quality (effects) and yield (amount of buds).
--
-- utils/   helpers the other files share
-- server/  changes the game, the server decides
-- quality/ quality rules and what the player sees
-- The folders are only for order: every file is loaded on the
-- server and on players, singleplayer needs all of them.
------------------------------------------------------------
local modPath = ...
local folder = modPath .. "/Lua/"

-- same guard as in dealer.lua against the duplicate LuaCs run
if not File.Exists(folder .. "config.lua") then return end

local function load(file, ...)
    return loadfile(folder .. file)(...)
end

local CONFIG = load("config.lua")

local setQuality = load("utils/lock.lua")
load("quality/cannabis.lua", CONFIG)
local getYield, setYield = load("utils/yield.lua", CONFIG)
local levelOdds = load("utils/odds.lua", CONFIG)

load("server/plant.lua", CONFIG, getYield, setYield, setQuality)
load("server/process.lua", CONFIG, setQuality)
load("server/smoking.lua", CONFIG)
load("server/decon.lua", CONFIG, getYield, setYield, setQuality, levelOdds)

local stars = load("quality/tooltip.lua", CONFIG, getYield)
load("quality/decon_list.lua", CONFIG, getYield, stars, levelOdds)
