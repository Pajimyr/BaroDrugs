------------------------------------------------------------
-- CONFIG: which items carry which value.
------------------------------------------------------------
return {
    cannabisItems = {
        marihuana_seed = true,
        marihuana_fresh = true,
        marihuana = true,
        blunt = true,
    },
    -- only what can still turn into a seed
    yieldItems = {
        marihuana_seed = true,
        marihuana_fresh = true,
    },

    -- deconstructing a bud, 0.12 means 12 %

    -- chance to get nothing but organic fiber,
    -- by the higher of the two values of the bud
    destroy = { 0.10, 0.20, 0.30 },

    -- chance to lose one star, by the current level
    downgrade = { 0, 0.15, 0.20 },

    -- upgrade[current level][new level]
    cannabisUpgrade = {
        { [2] = 0.12, [3] = 0.02 },
        { [3] = 0.15 },
        {},
    },
    yieldUpgrade = {
        { [2] = 0.09, [3] = 0.015 },
        { [3] = 0.11 },
        {},
    },

    -- upgrade chances are multiplied by this,
    -- depending on the level of the OTHER value
    penalty = { 1, 0.5, 0.2 },
}
