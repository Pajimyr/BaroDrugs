------------------------------------------------------------
-- CONFIG: which items carry which value.
------------------------------------------------------------
return {
    -- true on a player's machine in multiplayer. The server decides
    -- everything there and sends the result to the players
    isGuest = function() return CLIENT and Game.IsMultiplayer end,

    -- smoking: how much smoke one second of a blunt gives
    -- (a whole blunt lasts about 7 seconds)
    smokePerSecond = 12,

    -- High goes up to 150, reaching it kills on the spot
    deadlyHigh = 149,

    -- afflictions from 1 to 3 stars
    highAfflictions = { "marihuana_high", "marihuana_high2", "marihuana_high3" },
    smokeAfflictions = { "marihuana_smoke", "marihuana_smoke2", "marihuana_smoke3" },

    -- Unresponsiveness from 1 to 3 stars, delay in seconds
    unresponsiveness = {
        { affliction = "drugs_unresponsiveness", delay = 0.2 },
        { affliction = "drugs_unresponsiveness2", delay = 0.35 },
        { affliction = "drugs_unresponsiveness3", delay = 0.5 },
    },
    -- the delay shrinks over this many last seconds
    unresponsivenessFade = 10,

    -- addiction: 14 for a whole blunt (about 7 seconds)
    addictionPerSecond = 2,
    -- how much withdrawal one second of smoking takes away
    withdrawalReliefPerSecond = 8,
    -- damage healed by a whole blunt, from 1 to 3 stars
    painRelief = { 10, 14, 18 },
    bluntSeconds = 7,

    -- input delay of the withdrawal, the strongest first
    withdrawalDelay = {
        { from = 80, delay = 0.4 },
        { from = 40, delay = 0.15 },
    },

    -- High from which it is a bad trip
    badTripHigh = 70,
    -- how much faster the picture wobbles in a bad trip, 0 = as usual
    waveSpeed = 80,

    -- what a bad trip may bring: chance in % from 1 to 3 stars,
    -- lasting from..to seconds
    badTrip = {
        { affliction = "drugs_nausea", byQuality = true, chance = { 100, 100, 100 }, from = 30, to = 60 },
        { affliction = "drugs_unresponsiveness", byQuality = true, chance = { 40, 50, 60 }, from = 30, to = 60 },
        { affliction = "drugs_stumbling", byQuality = true, chance = { 30, 40, 50 }, from = 30, to = 60 },
        { affliction = "drugs_clumsy", byQuality = true, chance = { 30, 40, 50 }, from = 30, to = 60 },
        { affliction = "drugs_psychosis", chance = { 20, 30, 40 }, from = 180, to = 180 },
    },
    -- seconds of hangover by quality
    hangover = { 30, 45, 60 },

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
