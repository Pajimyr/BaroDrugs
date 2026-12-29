------------------------------------------------------------
-- STOCK: a dealer does not offer everything. Every variant
-- is rolled when the dealer appears, the rarer the less
-- often. The rarity is the same as when breeding: the odds
-- of getting that level from a 1 star bud (Lua/config.lua).
------------------------------------------------------------
local CONFIG, variants, levelOdds = ...

local cannabisRarity = levelOdds(1, CONFIG.cannabisUpgrade, 1)
local yieldRarity = levelOdds(1, CONFIG.yieldUpgrade, 1)

LuaUserData.RegisterType("Barotrauma.Location+StoreInfo")
-- without this Lua gets a copy of the C# list as a table, so
-- Clear and Add would not exist and nothing would change
LuaUserData.RegisterType("System.Collections.Generic.List`1[[Barotrauma.PurchasedItem]]")
local locationType = LuaUserData.RegisterType("Barotrauma.Location")
-- tells multiplayer players about the new stock
LuaUserData.MakeMethodAccessible(locationType, "NotifyStoresChanged")

-- chance that the item is on offer, 1 for items without variants
local function offerChance(identifier)
    local base, quality, yield = variants.parse(identifier)
    if not base then return 1 end

    local chance = cannabisRarity[quality]
    if base == "marihuana_seed" then chance = chance * yieldRarity[yield] end
    return chance
end

local function restock(location, dealerId)
    local store = location.GetStore(dealerId)
    if store == nil then return end

    -- the game's full list with fresh amounts, we keep a part
    store.Stock.Clear()
    for entry in store.CreateStock() do
        if math.random() < offerChance(entry.ItemPrefab.Identifier.Value) then
            store.Stock.Add(entry)
        end
    end

    -- discounts may only point at what is on offer
    store.GenerateSpecials()
    location.NotifyStoresChanged()
end

return restock
