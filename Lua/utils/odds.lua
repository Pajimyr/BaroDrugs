------------------------------------------------------------
-- ODDS: how likely a deconstructed bud gives a seed of each
-- level. The server rolls with it, the player sees it.
------------------------------------------------------------
local CONFIG = ...

-- chance of getting each level 1-3, the sum is always 1
local function levelOdds(level, upgrade, otherLevel)
    local odds = { 0, 0, 0 }
    local same = 1

    for better = level + 1, 3 do
        odds[better] = upgrade[level][better] * CONFIG.penalty[otherLevel]
        same = same - odds[better]
    end

    if level > 1 then
        odds[level - 1] = CONFIG.downgrade[level]
        same = same - odds[level - 1]
    end

    odds[level] = same
    return odds
end

return levelOdds
