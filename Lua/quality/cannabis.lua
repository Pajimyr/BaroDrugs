------------------------------------------------------------
-- CANNABIS: the game's own quality (yellow stars). The game
-- gives new items 0, our lowest level is 1.
------------------------------------------------------------
local CONFIG = ...

local function isOurs(item)
    return CONFIG.cannabisItems[item.Prefab.Identifier.Value]
end

Hook.Add("item.created", "drugs.defaultQuality", function(item)
    if isOurs(item) and item.Quality == 0 then item.Quality = 1 end
end)

-- something may set 0 again later (the console spawnitem does),
-- so check every change of the quality as well
Hook.Patch("drugs.minQuality", "Barotrauma.Items.Components.Quality", "set_QualityLevel",
    function(quality, ptable)
        if quality.QualityLevel == 0 and isOurs(quality.Item) then
            quality.QualityLevel = 1
        end
    end,
    Hook.HookMethodType.After)
