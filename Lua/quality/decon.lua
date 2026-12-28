------------------------------------------------------------
-- DECONSTRUCTING: a bud gives either organic fiber or a
-- seed. The seed can be better or worse than the bud, each
-- of the two values is rolled on its own.
------------------------------------------------------------
local CONFIG, getYield, setYield, stars, setQuality = ...

local newSeeds = {} -- values for seeds being created

-- chance of getting each level 1-3, the sum is always 1
local function levelOdds(level, upgrade, otherLevel)
    local odds = { 0, 0, 0 }
    local same = 1

    for better = level + 1, 3 do
        odds[better] = upgrade[level][better] * CONFIG.penalty[otherLevel]
        same = same - odds[better]
    end

    if level > 1 then
        odds[level - 1] = CONFIG.downgrade[level]
        same = same - odds[level - 1]
    end

    odds[level] = same
    return odds
end

-- one random number picks a level according to the odds
local function rollLevel(odds)
    local roll = math.random()
    local limit = 0

    for level = 1, 3 do
        limit = limit + odds[level]
        if roll < limit then return level end
    end
    return 1
end

local function spawn(identifier, inventory)
    local prefab = ItemPrefab.GetItemPrefab(identifier)
    Entity.Spawner.AddItemToSpawnQueue(prefab, inventory)
end

-- called from fresh_bud.xml just before the bud is removed
Hook.Add("drugs.deconstructed", "drugs.seedRoll", function(effect, deltaTime, bud)
    if CONFIG.isGuest() then return end
    local machine = bud.ParentInventory.Owner
    local output = machine.GetComponentString("Deconstructor").OutputContainer.Inventory

    local cannabis = bud.Quality
    local yield = getYield(bud)

    if math.random() < CONFIG.destroy[math.max(cannabis, yield)] then
        spawn("organicfiber", output)
        return
    end

    local newCannabis = rollLevel(levelOdds(cannabis, CONFIG.cannabisUpgrade, yield))
    local newYield = rollLevel(levelOdds(yield, CONFIG.yieldUpgrade, cannabis))

    table.insert(newSeeds, { cannabis = newCannabis, yield = newYield })
    spawn("marihuana_seed", output)
end)

-- both values are set while the seed is being created, before
-- it gets into a slot, so it never lands on a wrong stack
Hook.Add("item.created", "drugs.seedValues", function(item)
    if #newSeeds == 0 or item.Prefab.Identifier.Value ~= "marihuana_seed" then return end

    local values = table.remove(newSeeds, 1)
    setQuality(item, values.cannabis)
    setYield(item, values.yield)
end)

Hook.Add("roundStart", "drugs.deconReset", function() newSeeds = {} end)

------------------------------------------------------------
-- The list "Deconstructs into" would say x0 for our items,
-- because the game does not know the odds. Show the chance
-- of fiber or seed for the bud that is next in line. The
-- tooltip of the seed lists the chances of its qualities.
------------------------------------------------------------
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
    local cannabis = bud.Quality
    local yield = getYield(bud)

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
        if item.Prefab.Identifier.Value == "marihuana_fresh" then bud = item end
    end
    return bud
end

Hook.Patch("drugs.deconList", "Barotrauma.Items.Components.Deconstructor", "RefreshOutputDisplay",
    function(machine, ptable)
        local list = machine.outputDisplayListBox
        local bud = nextBud(machine)
        if list == nil or bud == nil then return end

        local destroy = CONFIG.destroy[math.max(bud.Quality, getYield(bud))]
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
