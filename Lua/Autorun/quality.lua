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
local variants = load("utils/variants.lua")
local levelOdds = load("utils/odds.lua", CONFIG)

load("quality/cannabis.lua", variants)

load("server/plant.lua", CONFIG, variants)
load("server/smoking.lua", CONFIG)
load("server/badtrip.lua", CONFIG)
load("server/decon.lua", CONFIG, variants, levelOdds)

local stars = load("quality/tooltip.lua", variants)
load("quality/store.lua", variants, stars)
load("quality/decon_list.lua", CONFIG, variants, stars, levelOdds)
load("unresponsiveness.lua", CONFIG)
load("waves.lua", CONFIG)
