------------------------------------------------------------
-- The list "Deconstructs into" would say x0 for our items,
-- because the game does not know the odds. Show the chance
-- of fiber or seed for the bud that is next in line. The
-- tooltip of the seed lists the chances of its qualities.
------------------------------------------------------------
local CONFIG, variants, stars, levelOdds = ...

if not CLIENT then return end

local machineType = LuaUserData.RegisterType("Barotrauma.Items.Components.Deconstructor")
LuaUserData.MakeFieldAccessible(machineType, "outputDisplayListBox")

local RichString = LuaUserData.CreateStatic("Barotrauma.RichString")
local TOOLTIP_TITLE = "\n\nIf you get a seed:"

-- 0.015 -> "1.5%", 0.9 -> "90%"
local function asPercent(chance)
    local text = string.format("%.1f", chance * 100):gsub("%.0$", "")
    return text .. "%"
end

local function oddsLine(name, odds)
    local line = "\n" .. name .. ":"
    for level = 1, 3 do
        if odds[level] > 0 then
            line = line .. "  " .. stars(level) .. " " .. asPercent(odds[level])
        end
    end
    return line
end

local function setSeedTooltip(icon, bud)
    local _, cannabis, yield = variants.of(bud)

    -- cut off what we added last time, keep the game's text
    local text = icon.ToolTip.NestedStr.Value
    local ours = text:find(TOOLTIP_TITLE, 1, true)
    if ours then text = text:sub(1, ours - 1) end

    text = text .. TOOLTIP_TITLE
        .. oddsLine("Cannabis", levelOdds(cannabis, CONFIG.cannabisUpgrade, yield))
        .. oddsLine("Yield", levelOdds(yield, CONFIG.yieldUpgrade, cannabis))
    icon.ToolTip = RichString.Rich(text)
end

-- the game takes the last item of the input first
local function nextBud(machine)
    local bud = nil
    for item in machine.InputContainer.Inventory.AllItems do
        if variants.of(item) == "marihuana_fresh" then bud = item end
    end
    return bud
end

Hook.Patch("drugs.deconList", "Barotrauma.Items.Components.Deconstructor", "RefreshOutputDisplay",
    function(machine, ptable)
        local list = machine.outputDisplayListBox
        local bud = nextBud(machine)
        if list == nil or bud == nil then return end

        local _, cannabis, yield = variants.of(bud)
        local destroy = CONFIG.destroy[math.max(cannabis, yield)]
        local percent = math.floor(destroy * 100 + 0.5)
        local chances = {
            organicfiber = percent .. "%",
            marihuana_seed = (100 - percent) .. "%",
        }

        local zero = tostring(TextManager.GetWithVariable("campaignstore.quantity", "[amount]", "0"))
        for child in list.Content.Children do
            local label = child.FindChild("OutputItemCount", true)
            local chance = chances[tostring(child.UserData)]
            if label ~= nil and chance ~= nil and tostring(label.Text) == zero then
                label.Text = chance
            end

            if tostring(child.UserData) == "marihuana_seed" then
                setSeedTooltip(child, bud)
            end
        end
    end,
    Hook.HookMethodType.After)
