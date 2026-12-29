------------------------------------------------------------
-- PLANT: a seed variant already grows the matching buds
-- (see its XML). Here only: a better yield means more buds.
--
-- 1. the plant starts a tick      -> remember its yield
-- 2. it orders a bud to be spawned -> remember which one
-- 3. the tick ends                -> maybe order one more
------------------------------------------------------------
local CONFIG, variants = ...

-- chance of one extra bud for each produced bud
local EXTRA_BUD = { 0, 0.35, 0.75 }

local plantYield = nil -- yield of the plant that is producing now
local orderedBud = nil -- what that plant has just ordered

Hook.Patch("drugs.plantStart", "Barotrauma.Items.Components.Growable", "OnGrowthTick",
    function(growable, ptable)
        if CONFIG.isGuest() then return end
        local base, _, yield = variants.of(growable.Item)
        if base ~= "marihuana_seed" then return end
        plantYield = yield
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
        if plantYield == nil then return end
        orderedBud = { prefab = ptable["itemPrefab"], position = ptable["worldPosition"] }
    end,
    Hook.HookMethodType.Before)

Hook.Patch("drugs.plantEnd", "Barotrauma.Items.Components.Growable", "OnGrowthTick",
    function(growable, ptable)
        local yield = plantYield
        -- cleared first, so our own extra order below is not
        -- caught by plantOrder as if the plant made it
        plantYield = nil

        -- orderedBud stays nil when the plant produced nothing
        if orderedBud == nil then return end

        if math.random() < EXTRA_BUD[yield] then
            Entity.Spawner.AddItemToSpawnQueue(orderedBud.prefab, orderedBud.position)
        end
        orderedBud = nil
    end,
    Hook.HookMethodType.After)
