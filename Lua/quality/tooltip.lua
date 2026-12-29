------------------------------------------------------------
-- TOOLTIP: stars after the quality text and a second line
-- for yield, both in the game's color of that level.
-- The game font has no real star glyph, so it is a "*".
------------------------------------------------------------
local variants = ...

if not CLIENT then return end

local RichString = LuaUserData.CreateStatic("Barotrauma.RichString")
local slotType = LuaUserData.RegisterType("Barotrauma.Inventory+SlotReference")
LuaUserData.MakePropertyAccessible(slotType, "Tooltip")

-- the same names and colors as the game uses for quality
local LEVELS = { "Good", "Excellent", "Masterwork" }

local function colored(level, text)
    local color = "gui.itemqualitycolor" .. string.lower(LEVELS[level])
    return "‖color:" .. color .. "‖" .. text .. "‖color:end‖"
end

local function stars(level)
    return colored(level, string.rep("*", level))
end

Hook.Patch("drugs.tooltipStars", "Barotrauma.Inventory+SlotReference", "RefreshTooltip",
    function(slot, ptable)
        local item = slot.Item
        if item == nil then return end
        local base, quality, yield = variants.of(item)
        if not base then return end

        local extra = " " .. stars(quality)
        if base == "marihuana_seed" or base == "marihuana_fresh" then
            extra = extra .. "\n" .. colored(yield, "(" .. LEVELS[yield] .. " Yield)") .. " " .. stars(yield)
        end

        -- the second line of the tooltip is the quality text
        local text = slot.Tooltip.NestedStr.Value
        text = text:gsub("\n[^\n]*", function(line) return line .. extra end, 1)
        slot.Tooltip = RichString.Rich(text)
    end,
    Hook.HookMethodType.After)

return stars
