------------------------------------------------------------
-- PLANT: buds get both values of the seed they grew from,
-- and a better yield means more buds.
--
-- 1. the plant decides to produce  -> remember its values
-- 2. it orders a bud to be spawned -> put them in a queue
-- 3. the bud is created            -> take them and apply
------------------------------------------------------------
local CONFIG, getYield, setYield, setQuality = ...

-- chance of one extra bud for each produced bud
local EXTRA_BUD = { 0, 0.35, 0.75 }

local plantValues = nil -- values of the plant that is producing now
local orderedBud = nil  -- what that plant has just ordered
local queue = {}      -- values waiting for their buds, oldest first

Hook.Patch("drugs.plantStart", "Barotrauma.Items.Components.Growable", "OnGrowthTick",
    function(growable, ptable)
        if CONFIG.isGuest() then return end
        local seed = growable.Item
        if not CONFIG.yieldItems[seed.Prefab.Identifier.Value] then return end
        plantValues = { cannabis = seed.Quality, yield = getYield(seed) }
        orderedBud = nil
    end,
    Hook.HookMethodType.Before)

Hook.Patch("drugs.plantOrder", "Barotrauma.EntitySpawner", "AddItemToSpawnQueue",
    {
        "Barotrauma.ItemPrefab",
        "Microsoft.Xna.Framework.Vector2",
        "System.Nullable`1[System.Single]",
        "System.Nullable`1[System.Int32]",
        "System.Action`1[Barotrauma.Item]",
    },
    function(spawner, ptable)
        if plantValues == nil then return end
        orderedBud = { prefab = ptable["itemPrefab"], position = ptable["worldPosition"] }
        table.insert(queue, plantValues)
    end,
    Hook.HookMethodType.Before)

Hook.Patch("drugs.plantEnd", "Barotrauma.Items.Components.Growable", "OnGrowthTick",
    function(growable, ptable)
        local values = plantValues
        -- cleared first, so our own extra order below is not
        -- caught by plantOrder as if the plant made it
        plantValues = nil

        -- orderedBud stays nil when the plant produced nothing
        if orderedBud == nil then return end

        if math.random() < EXTRA_BUD[values.yield] then
            table.insert(queue, values)
            Entity.Spawner.AddItemToSpawnQueue(orderedBud.prefab, orderedBud.position)
        end
        orderedBud = nil
    end,
    Hook.HookMethodType.After)

Hook.Add("item.created", "drugs.budValues", function(item)
    if #queue == 0 or item.Prefab.Identifier.Value ~= "marihuana_fresh" then return end

    local values = table.remove(queue, 1)
    setQuality(item, values.cannabis)
    setYield(item, values.yield)
end)

-- nothing from the previous round may leak into the next one
Hook.Add("roundStart", "drugs.plantReset", function() queue = {} end)
