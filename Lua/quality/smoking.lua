------------------------------------------------------------
-- SMOKING: a blunt fills the hidden smoke affliction of its
-- quality. A better High wipes the weaker High and smoke, a weaker
-- blunt adds to the better one. A High of 150 kills.
------------------------------------------------------------
local CONFIG = ...

local function strength(character, identifier)
    local affliction = character.CharacterHealth.GetAffliction(identifier)
    if affliction == nil then return 0 end
    return affliction.Strength
end

local function add(character, identifier, amount)
    local affliction = AfflictionPrefab.Prefabs[identifier].Instantiate(amount)
    character.CharacterHealth.ApplyAffliction(character.AnimController.MainLimb, affliction)
end

-- quality of what the character already has in them
local function currentLevel(character)
    for level = 3, 1, -1 do
        if strength(character, CONFIG.highAfflictions[level]) > 0
            or strength(character, CONFIG.smokeAfflictions[level]) > 0 then
            return level
        end
    end
    return 1
end

local function clear(character, identifier)
    local affliction = character.CharacterHealth.GetAffliction(identifier)
    if affliction ~= nil then affliction.Strength = 0 end
end

-- once a better High kicks in, the weaker high and smoke are gone
local function dropWeaker(character)
    for level = 3, 2, -1 do
        if strength(character, CONFIG.highAfflictions[level]) > 0 then
            for lower = 1, level - 1 do
                clear(character, CONFIG.highAfflictions[lower])
                clear(character, CONFIG.smokeAfflictions[lower])
            end
            return
        end
    end
end

-- in singleplayer the camera stays on your corpse and dead characters'
-- afflictions never decay, so the screen effects would stay forever
local function sober(character)
    for affliction in character.CharacterHealth.GetAllAfflictions() do
        if string.find(affliction.Prefab.Identifier.Value, "^marihuana_") then
            affliction.Strength = 0
        end
    end
end

-- called from blunt.xml every frame while smoking
Hook.Add("drugs.smoked", "drugs.smoke", function(effect, deltaTime, blunt)
    if CONFIG.isGuest() then return end
    local character = blunt.ParentInventory.Owner
    local level = math.max(blunt.Quality, currentLevel(character))

    add(character, CONFIG.smokeAfflictions[level], CONFIG.smokePerSecond * deltaTime)
end)

-- also watch the other ways to get High, like the console
local ticks = 0

Hook.Add("think", "drugs.watchHigh", function()
    ticks = ticks + 1
    if ticks < 15 then return end -- four times a second
    ticks = 0

    for character in Character.CharacterList do
        if character.IsDead then
            sober(character)
        elseif not CONFIG.isGuest() then
            dropWeaker(character)
            local level = currentLevel(character)

            if strength(character, CONFIG.highAfflictions[level]) >= CONFIG.deadlyHigh then
                character.Kill(CauseOfDeathType.Suffocation, nil)
            end
        end
    end
end)
