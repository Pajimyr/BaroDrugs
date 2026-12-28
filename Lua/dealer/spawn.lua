------------------------------------------------------------
-- SPAWN: at round start each dealer may appear in the outpost
-- together with their own store.
------------------------------------------------------------
local DEALERS = ...

local NPCSet = LuaUserData.CreateStatic("Barotrauma.NPCSet")

local function isLivingQuarters(hull)
    for tag in hull.OutpostModuleTags do
        if tag.Value == "crewmodule" then return true end
    end
    return false
end

local function findSpawnPoint()
    for _, spawnPoint in pairs(WayPoint.WayPointList) do
        local hull = spawnPoint.CurrentHull
        if spawnPoint.Submarine == Level.Loaded.StartOutpost
            and spawnPoint.SpawnType == SpawnType.Path
            and hull ~= nil
            and isLivingQuarters(hull) then
            return spawnPoint
        end
    end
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
end

Hook.Add("roundStart", "drugs.dealer", function()
    if CLIENT and Game.IsMultiplayer then return end
    if not Level.IsLoadedOutpost then return end

    for dealerId, dealer in pairs(DEALERS) do
        if math.random() <= dealer.chance then spawnDealer(dealerId) end
    end
end)
