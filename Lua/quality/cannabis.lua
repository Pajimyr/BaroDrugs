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

local function countAt(inventory, index)
    local count = 0
    for _ in inventory.GetItemsAt(index) do count = count + 1 end
    return count
end

local function tryMove(item, inventory, index)
    return isStorageSlot(inventory, index)
        and inventory.CanBePutInSlot(item, index)
        and inventory.TryPutItem(item, index, false, false, nil)
end

-- first a stack that takes the item, then an empty slot
local function moveToOtherSlot(item, inventory, current)
    for _, wantEmpty in ipairs({ false, true }) do
        for index = 0, inventory.Capacity - 1 do
            local isEmpty = inventory.GetItemAt(index) == nil
            if index ~= current and isEmpty == wantEmpty and tryMove(item, inventory, index) then
                return true
            end
        end
    end
    return false
end

-- join a bigger stack of the same kind. With equal sizes the
-- earlier slot wins, so two items never just swap places
local function joinStack(item, inventory, current)
    if not isStorageSlot(inventory, current) then return end
    local size = countAt(inventory, current)

    for index = 0, inventory.Capacity - 1 do
        local other = countAt(inventory, index)
        local better = other > size or (other == size and index < current)
        if index ~= current and other > 0 and better and tryMove(item, inventory, index) then
            return
        end
    end
end

local function isMixed(item, inventory, current)
    for other in inventory.GetItemsAt(current) do
        if other.Quality ~= item.Quality then return true end
    end
    return false
end

-- the game puts a new item into a slot first and may change its
-- quality afterwards: split mixed stacks, join matching ones
local function fixStack(item)
    local inventory = item.ParentInventory
    if item.Removed or inventory == nil then return end

    local current = inventory.FindIndex(item)
    if not isMixed(item, inventory, current) then
        joinStack(item, inventory, current)
    elseif not moveToOtherSlot(item, inventory, current) then
        item.Drop(nil) -- no room anywhere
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

        -- only items already in a slot, so loading a save does not
        -- rearrange stacks. One frame later the game is done with it
        if item.ParentInventory ~= nil and not CONFIG.isGuest() then
            Timer.NextFrame(function() fixStack(item) end)
        end
    end,
    Hook.HookMethodType.After)
