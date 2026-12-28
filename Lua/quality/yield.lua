------------------------------------------------------------
-- YIELD: the game has only one quality number, so yield is
-- a tag on the item: yield_2 or yield_3, no tag means 1.
-- Tags are saved together with the item.
------------------------------------------------------------
local CONFIG = ...

local function getYield(item)
    if item.HasTag("yield_3") then return 3 end
    if item.HasTag("yield_2") then return 2 end
    return 1
end

local function setYield(item, level)
    item.RemoveTag("yield_2")
    item.RemoveTag("yield_3")
    if level > 1 then item.AddTag("yield_" .. level) end
end

LuaUserData.RegisterType("Barotrauma.Inventory+ItemSlot")

-- the game does not look at tags when stacking, so we refuse
-- to put items with a different yield on one stack
Hook.Patch("drugs.yieldStack", "Barotrauma.Inventory+ItemSlot", "CanBePut",
    { "Barotrauma.Item", "System.Boolean" },
    function(slot, ptable)
        local item = ptable["item"]
        if item == nil or not CONFIG.yieldItems[item.Prefab.Identifier.Value] then return end

        for stacked in slot.Items do
            if getYield(stacked) ~= getYield(item) then return false end
        end
    end,
    Hook.HookMethodType.After)


return getYield
