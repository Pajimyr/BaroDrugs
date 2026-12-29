------------------------------------------------------------
-- SMOKING: a blunt fills the hidden smoke affliction of its
-- quality. It also builds addiction, eases the
-- withdrawal and heals a bit of damage. A better quality takes
-- over the weaker High and smoke, a weaker blunt adds to the
-- better one. A High of 150 kills.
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

-- add the whole strength of one affliction to another
local function move(character, from, to)
    local amount = strength(character, from)
    if amount == 0 then return end

    local total = strength(character, to) + amount
    if character.CharacterHealth.GetAffliction(to) == nil then add(character, to, amount) end
    -- adding scales with the maximum health, setting does not
    local target = character.CharacterHealth.GetAffliction(to)
    if target ~= nil then target.Strength = total end
    clear(character, from)
end

-- the best quality counts: the weaker high and smoke join it
local function upgrade(character, level)
    for lower = 1, level - 1 do
        move(character, CONFIG.highAfflictions[lower], CONFIG.highAfflictions[level])
        move(character, CONFIG.smokeAfflictions[lower], CONFIG.smokeAfflictions[level])

        local suffix = lower == 1 and "" or lower
        clear(character, "marihuana_hyperactivity" .. suffix)
    end
end

-- in singleplayer the camera stays on your corpse and dead characters'
-- afflictions never decay, so the screen effects would stay forever
local function sober(character)
    for affliction in character.CharacterHealth.GetAllAfflictions() do
        if string.find(affliction.Prefab.Identifier.Value, "^marihuana_")
            or string.find(affliction.Prefab.Identifier.Value, "^drugs_") then
            affliction.Strength = 0
        end
    end
end

-- called from blunt.xml every frame while smoking
Hook.Add("drugs.smoked", "drugs.smoke", function(effect, deltaTime, blunt)
    if CONFIG.isGuest() then return end
    local character = blunt.ParentInventory.Owner
    local level = math.max(blunt.Quality, currentLevel(character))
    upgrade(character, level)

    add(character, CONFIG.smokeAfflictions[level], CONFIG.smokePerSecond * deltaTime)
    add(character, "marihuana_addiction", CONFIG.addictionPerSecond * deltaTime)

    local withdrawal = character.CharacterHealth.GetAffliction("marihuana_withdrawal")
    if withdrawal ~= nil then
        withdrawal.Strength = math.max(0, withdrawal.Strength - CONFIG.withdrawalReliefPerSecond * deltaTime)
    end

    -- kills the pain, by the quality of this blunt
    character.CharacterHealth.ReduceAfflictionOnAllLimbs("damage",
        CONFIG.painRelief[blunt.Quality] / CONFIG.bluntSeconds * deltaTime)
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
            local level = currentLevel(character)
            upgrade(character, level)

            if strength(character, CONFIG.highAfflictions[level]) >= CONFIG.deadlyHigh then
                character.Kill(CauseOfDeathType.Suffocation, nil)
            end
        end
    end
end)
