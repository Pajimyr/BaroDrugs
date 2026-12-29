------------------------------------------------------------
-- SPAWN: at round start each dealer may appear in the outpost
-- together with their own store.
------------------------------------------------------------
local DEALERS, restock = ...

local NPCSet = LuaUserData.CreateStatic("Barotrauma.NPCSet")

local function hasTag(hull, name)
    for tag in hull.OutpostModuleTags do
        if tag.Value == name then return true end
    end
    return false
end

-- a point inside the outpost where an NPC can stand
local function isStandable(spawnPoint)
    return spawnPoint.Submarine == Level.Loaded.StartOutpost
        and spawnPoint.SpawnType == SpawnType.Path
        and spawnPoint.CurrentHull ~= nil
        and spawnPoint.Ladders == nil
        and spawnPoint.Stairs == nil
        and spawnPoint.ConnectedDoor == nil
end

-- best: living quarters, second: hallway, last: anywhere
local function findSpawnPoint()
    local hallway, anywhere

    for _, spawnPoint in pairs(WayPoint.WayPointList) do
        if isStandable(spawnPoint) then
            local hull = spawnPoint.CurrentHull
            if hasTag(hull, "crewmodule") then return spawnPoint end

            if hasTag(hull, "hallwayhorizontal") then
                hallway = hallway or spawnPoint
            end
            anywhere = anywhere or spawnPoint
        end
    end

    return hallway or anywhere
end

local function spawnDealer(dealerId)
    local spawnPoint = findSpawnPoint()
    local prefab = NPCSet.Get(DEALERS[dealerId].npcSet, dealerId)
    if spawnPoint == nil or prefab == nil then return end

    local location = Level.Loaded.StartLocation
    if location.Stores == nil then location.CreateStores() end
    location.AddNewStore(dealerId)

    Entity.Spawner.AddCharacterToSpawnQueue(CharacterPrefab.HumanSpeciesName,
        spawnPoint.WorldPosition, prefab.CreateCharacterInfo(), function(npc)
            npc.HumanPrefab = prefab
            npc.SetOriginalTeamAndChangeTeam(CharacterTeamType.FriendlyNPC, true)
            prefab.GiveItems(npc, npc.Submarine, spawnPoint)
            prefab.InitializeCharacter(npc, spawnPoint)
        end)

    -- last, so an error here cannot stop the dealer from appearing
    restock(location, dealerId)
end

Hook.Add("roundStart", "drugs.dealer", function()
    if CLIENT and Game.IsMultiplayer then return end
    if not Level.IsLoadedOutpost then return end

    for dealerId, dealer in pairs(DEALERS) do
        if math.random() <= dealer.chance then spawnDealer(dealerId) end
    end
end)
