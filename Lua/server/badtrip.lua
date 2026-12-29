------------------------------------------------------------
-- BAD TRIP: when High gets over 70, every debuff is rolled once.
-- The bad trip then stays until the High is completely over.
-- Each debuff lasts on its own. When all of that is gone, the
-- hangover comes. Two hidden afflictions remember it:
-- drugs_episode until the hangover, drugs_spoiled until the high
-- is over, so the buffs cannot come back.
------------------------------------------------------------
local CONFIG = ...

local SUFFIX = { "", "2", "3" }

local function strength(character, identifier)
    local affliction = character.CharacterHealth.GetAffliction(identifier)
    if affliction == nil then return 0 end
    return affliction.Strength
end

local function add(character, identifier, amount)
    local affliction = AfflictionPrefab.Prefabs[identifier].Instantiate(amount)
    character.CharacterHealth.ApplyAffliction(character.AnimController.MainLimb, affliction)
end

-- quality of the bad trip the character is in, nil if not in one
local function tripping(character)
    for level = 3, 1, -1 do
        if strength(character, CONFIG.highAfflictions[level]) >= CONFIG.badTripHigh then
            return level
        end
    end
end

local function roll(character, level)
    for _, debuff in ipairs(CONFIG.badTrip) do
        if math.random() * 100 < debuff.chance[level] then
            local identifier = debuff.affliction
            if debuff.byQuality then identifier = identifier .. SUFFIX[level] end
            add(character, identifier, math.random(debuff.from, debuff.to))
        end
    end
end

-- still some High, or smoke that will turn into it
local function high(character)
    for level = 1, 3 do
        if strength(character, CONFIG.highAfflictions[level]) > 0
            or strength(character, CONFIG.smokeAfflictions[level]) > 0 then
            return true
        end
    end
    return false
end

local function set(character, identifier, value)
    local affliction = character.CharacterHealth.GetAffliction(identifier)
    if affliction == nil then
        if value == 0 then return end
        add(character, identifier, value)
        affliction = character.CharacterHealth.GetAffliction(identifier)
    end
    -- adding scales with the maximum health, setting does not
    if affliction ~= nil then affliction.Strength = value end
end

-- the bad trip stays from 70 High until there is no High left
local function keepBadTrip(character, level)
    local spoiled = math.floor(strength(character, "drugs_spoiled") + 0.5)
    if level and level > spoiled then spoiled = level end
    if spoiled == 0 then return end

    local over = not high(character)
    set(character, "drugs_spoiled", over and 0 or spoiled)
    -- how bad it looks follows the current High, never under 70
    local look = CONFIG.badTripHigh
    for quality = 1, 3 do
        look = math.max(look, strength(character, CONFIG.highAfflictions[quality]))
    end
    for quality = 1, 3 do
        set(character, "marihuana_badtrip" .. SUFFIX[quality], (quality == spoiled and not over) and look or 0)
    end
end

local function suffering(character)
    if strength(character, "drugs_spoiled") > 0 then return true end
    for _, debuff in ipairs(CONFIG.badTrip) do
        for _, suffix in ipairs(debuff.byQuality and SUFFIX or { "" }) do
            if strength(character, debuff.affliction .. suffix) > 0 then return true end
        end
    end
    return false
end

local function update(character)
    local level = tripping(character)
    local episode = math.floor(strength(character, "drugs_episode") + 0.5)

    keepBadTrip(character, level)

    if level and episode == 0 then
        add(character, "drugs_episode", level)
        roll(character, level)
    elseif not level and episode > 0 and not suffering(character) then
        character.CharacterHealth.GetAffliction("drugs_episode").Strength = 0
        add(character, "drugs_hangover" .. SUFFIX[episode], CONFIG.hangover[episode])
    end
end

local ticks = 0

Hook.Add("think", "drugs.badTrip", function()
    if CONFIG.isGuest() then return end

    ticks = ticks + 1
    if ticks < 15 then return end -- four times a second
    ticks = 0

    for character in Character.CharacterList do
        if not character.IsDead then update(character) end
    end
end)
