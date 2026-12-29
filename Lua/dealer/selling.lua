------------------------------------------------------------
-- SELLING: dealer items can only be sold to their dealer.
------------------------------------------------------------
local DEALERS, variants = ...

local function isDealerItem(itemId)
    if itemId == nil then return false end
    for _, dealer in pairs(DEALERS) do
        if dealer.items[itemId] then return true end
    end
    return false
end

Hook.Patch("drugs.onlyDealerBuys", "Barotrauma.ItemPrefab", "GetPriceInfo",
    function(prefab, parameterTable)
        -- dealers list base items, a variant counts as its base
        local itemId = variants.parse(prefab.Identifier.Value) or prefab.Identifier.Value
        if not isDealerItem(itemId) then return end

        local store = parameterTable["store"]
        if store == nil then return end

        local dealer = DEALERS[store.Identifier.Value]
        if dealer == nil or not dealer.items[itemId] then return nil end
    end,
    Hook.HookMethodType.After)
