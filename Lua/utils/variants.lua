------------------------------------------------------------
-- VARIANTS: the identifier of an item says its cannabis
-- quality and yield. The base item is 1 star.
--   marihuana_2            quality 2
--   marihuana_seed_2_3     quality 2, yield 3
-- The items are made by tools/generate_variants.py.
------------------------------------------------------------

-- base identifier -> does it have a yield?
local HAS_YIELD = {
    marihuana = false,
    blunt = false,
    marihuana_seed = true,
    marihuana_fresh = true,
}

local variants = {}

-- "marihuana_seed_2_3" -> "marihuana_seed", 2, 3
-- returns nil for items that are not ours
function variants.parse(identifier)
    if HAS_YIELD[identifier] ~= nil then return identifier, 1, 1 end

    local base, quality, yield = identifier:match("^(.+)_([123])_([123])$")
    if base and HAS_YIELD[base] == true then
        return base, tonumber(quality), tonumber(yield)
    end

    base, quality = identifier:match("^(.+)_([23])$")
    if base and HAS_YIELD[base] == false then
        return base, tonumber(quality), 1
    end
end

function variants.of(item)
    return variants.parse(item.Prefab.Identifier.Value)
end

-- the opposite of parse
function variants.id(base, quality, yield)
    if HAS_YIELD[base] then
        if quality == 1 and yield == 1 then return base end
        return base .. "_" .. quality .. "_" .. yield
    end
    if quality == 1 then return base end
    return base .. "_" .. quality
end

return variants
