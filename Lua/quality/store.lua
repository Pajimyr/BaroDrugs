------------------------------------------------------------
-- STORE: stars for our rows in the vanilla store (buying,
-- selling, crate): in the name and in the tooltip.
------------------------------------------------------------
local variants, stars = ...

if not CLIENT then return end

local RichString = LuaUserData.CreateStatic("Barotrauma.RichString")
LuaUserData.RegisterType("Barotrauma.Store")
local ForceUpperCase = LuaUserData.CreateEnumTable("Barotrauma.ForceUpperCase")

-- " **", seeds also " (yield ***)", nil for other items
local function labelOf(prefab)
    local base, quality, yield = variants.parse(prefab.Identifier.Value)
    if not base then return end

    local label = " " .. stars(quality)
    if base == "marihuana_seed" then label = label .. " (yield " .. stars(yield) .. ")" end
    return label
end

Hook.Patch("drugs.storeStars", "Barotrauma.Store", "CreateItemFrame",
    function(store, ptable)
        local prefab = ptable["pi"].ItemPrefab
        local label = labelOf(prefab)
        if not label then return end

        local name = ptable.ReturnValue.FindChild("name", true)
        if name == nil then return end
        -- the store font writes in capitals, we keep "Marihuana"
        name.ForceUpperCase = ForceUpperCase.No
        name.Text = RichString.Rich(prefab.Name.Value .. label)
    end,
    Hook.HookMethodType.After)

-- the game rebuilds the row tooltip in SetOwnedText (on every
-- refresh), so the stars are added again right after it
Hook.Patch("drugs.storeTooltip", "Barotrauma.Store", "SetOwnedText",
    function(store, ptable)
        local row = ptable["itemComponent"]
        if row == nil or row.UserData == nil then return end
        local label = labelOf(row.UserData.ItemPrefab)
        if not label then return end

        -- the label goes after the first line, which is the item name
        local text = row.ToolTip.NestedStr.Value
        text = text:gsub("^[^\n]*", function(line) return line .. label end, 1)
        row.ToolTip = RichString.Rich(text)
    end,
    Hook.HookMethodType.After)
