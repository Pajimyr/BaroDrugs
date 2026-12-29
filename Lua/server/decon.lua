------------------------------------------------------------
-- DECONSTRUCTING: a bud gives either organic fiber or a
-- seed. The seed can be better or worse than the bud, each
-- of the two values is rolled on its own.
------------------------------------------------------------
local CONFIG, variants, levelOdds = ...

-- one random number picks a level according to the odds
local function rollLevel(odds)
    local roll = math.random()
    local limit = 0

    for level = 1, 3 do
        limit = limit + odds[level]
        if roll < limit then return level end
    end
    return 1
end

local function spawn(identifier, inventory)
    local prefab = ItemPrefab.GetItemPrefab(identifier)
    Entity.Spawner.AddItemToSpawnQueue(prefab, inventory)
end

-- called from fresh_bud.xml just before the bud is removed
Hook.Add("drugs.deconstructed", "drugs.seedRoll", function(effect, deltaTime, bud)
    if CONFIG.isGuest() then return end
    local machine = bud.ParentInventory.Owner
    local output = machine.GetComponentString("Deconstructor").OutputContainer.Inventory

    local _, cannabis, yield = variants.of(bud)

    if math.random() < CONFIG.destroy[math.max(cannabis, yield)] then
        spawn("organicfiber", output)
        return
    end

    local newCannabis = rollLevel(levelOdds(cannabis, CONFIG.cannabisUpgrade, yield))
    local newYield = rollLevel(levelOdds(yield, CONFIG.yieldUpgrade, cannabis))

    spawn(variants.id("marihuana_seed", newCannabis, newYield), output)
end)
