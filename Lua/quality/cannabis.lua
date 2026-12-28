------------------------------------------------------------
-- CANNABIS: the game's own quality (yellow stars). The game
-- gives new items 0, our lowest level is 1.
------------------------------------------------------------
local CONFIG = ...

local function isOurs(item)
    return CONFIG.cannabisItems[item.Prefab.Identifier.Value]
end

Hook.Add("item.created", "drugs.defaultQuality", function(item)
    if isOurs(item) and item.Quality == 0 then item.Quality = 1 end
end)

-- on a character only the normal slots count, not hands,
-- head and other equipment
local function isStorageSlot(inventory, index)
    if not LuaUserData.IsTargetType(inventory, "Barotrauma.CharacterInventory") then
        return true
    end
    return inventory.SlotTypes[index] == InvSlotType.Any
end

-- first a stack that takes the item, then an empty slot
local function moveToOtherSlot(item, inventory, current)
    for _, wantEmpty in ipairs({ false, true }) do
        for index = 0, inventory.Capacity - 1 do
            local isEmpty = inventory.GetItemAt(index) == nil
            if index ~= current and isEmpty == wantEmpty
                and isStorageSlot(inventory, index)
                and inventory.CanBePutInSlot(item, index)
                and inventory.TryPutItem(item, index, false, false, nil) then
                return true
            end
        end
    end
    return false
end

-- the game puts a new item on a stack first and may change
-- its quality afterwards, so a mixed stack has to be split
local function splitMixedStack(item)
    local inventory = item.ParentInventory
    if item.Removed or inventory == nil then return end

    local current = inventory.FindIndex(item)
    for other in inventory.GetItemsAt(current) do
        if other.Quality ~= item.Quality then
            if not moveToOtherSlot(item, inventory, current) then
                item.Drop(nil) -- no room anywhere
            end
            return
        end
    end
end

-- runs on every change of the quality
Hook.Patch("drugs.minQuality", "Barotrauma.Items.Components.Quality", "set_QualityLevel",
    function(quality, ptable)
        local item = quality.Item
        if not isOurs(item) then return end

        -- something may set 0 again (the console spawnitem does)
        if quality.QualityLevel == 0 then
            quality.QualityLevel = 1
        end

        -- one frame later, when the game is done with the item
        Timer.NextFrame(function() splitMixedStack(item) end)
    end,
    Hook.HookMethodType.After)
