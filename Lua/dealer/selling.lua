------------------------------------------------------------
-- SELLING: dealer items can only be sold to their dealer.
------------------------------------------------------------
local DEALERS = ...

local function isDealerItem(itemId)
    for _, dealer in pairs(DEALERS) do
        if dealer.items[itemId] then return true end
    end
    return false
end

Hook.Patch("drugs.onlyDealerBuys", "Barotrauma.ItemPrefab", "GetPriceInfo",
    function(prefab, parameterTable)
        local itemId = prefab.Identifier.Value
        if not isDealerItem(itemId) then return end

        local store = parameterTable["store"]
        if store == nil then return end

        local dealer = DEALERS[store.Identifier.Value]
        if dealer == nil or not dealer.items[itemId] then return nil end
    end,
    Hook.HookMethodType.After)
