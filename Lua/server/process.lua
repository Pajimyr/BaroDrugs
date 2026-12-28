------------------------------------------------------------
-- PROCESSING: cannabis quality survives drying and fabricating.
-- Each step remembers the quality of what goes in and gives
-- it to what comes out.
------------------------------------------------------------
local CONFIG, setQuality = ...

local dried = {}      -- qualities of buds that have just dried
local rolled = {}     -- qualities for blunts being fabricated
local lastWeed = nil  -- quality of the weed last used up

-- drying: called from fresh_bud.xml when the bud is dry
Hook.Add("drugs.dried", "drugs.driedQuality", function(effect, deltaTime, bud)
    if CONFIG.isGuest() then return end
    table.insert(dried, bud.Quality)
end)

-- rolling: the fabricator removes the ingredients first...
Hook.Patch("drugs.weedUsed", "Barotrauma.EntitySpawner", "AddItemToRemoveQueue",
    { "Barotrauma.Item", "System.Action`1[Barotrauma.Entity]" },
    function(spawner, ptable)
        local item = ptable["item"]
        if item ~= nil and item.Prefab.Identifier.Value == "marihuana" then
            lastWeed = item.Quality
        end
    end,
    Hook.HookMethodType.Before)

-- ...and then orders the blunt. Only the fabricator orders it
-- with a quality filled in (the console does not).
local function onBluntOrder(spawner, ptable)
    if lastWeed == nil or ptable["quality"] == nil then return end
    if ptable["itemPrefab"].Identifier.Value ~= "blunt" then return end
    table.insert(rolled, lastWeed)
end

-- into the output slot, or onto the floor when it is full
Hook.Patch("drugs.bluntToSlot", "Barotrauma.EntitySpawner", "AddItemToSpawnQueue",
    {
        "Barotrauma.ItemPrefab",
        "Barotrauma.Inventory",
        "System.Nullable`1[System.Single]",
        "System.Nullable`1[System.Int32]",
        "System.Action`1[Barotrauma.Item]",
        "System.Boolean",
        "System.Boolean",
        "Barotrauma.InvSlotType",
    },
    onBluntOrder, Hook.HookMethodType.Before)

Hook.Patch("drugs.bluntToFloor", "Barotrauma.EntitySpawner", "AddItemToSpawnQueue",
    {
        "Barotrauma.ItemPrefab",
        "Microsoft.Xna.Framework.Vector2",
        "Barotrauma.Submarine",
        "System.Nullable`1[System.Single]",
        "System.Nullable`1[System.Int32]",
        "System.Action`1[Barotrauma.Item]",
    },
    onBluntOrder, Hook.HookMethodType.Before)

-- the game writes its own quality after creating the item and may
-- send it to players right away, so ours has to be in place now
local WAITING = { marihuana = dried, blunt = rolled }

Hook.Add("item.created", "drugs.processedQuality", function(item)
    local queue = WAITING[item.Prefab.Identifier.Value]
    if queue == nil or #queue == 0 then return end

    setQuality(item, table.remove(queue, 1))
end)

Hook.Add("roundStart", "drugs.processReset", function()
    for _, queue in pairs(WAITING) do
        while #queue > 0 do table.remove(queue) end
    end
    lastWeed = nil
end)
