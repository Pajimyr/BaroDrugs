------------------------------------------------------------
-- LOCK: sets the cannabis quality of a new item and keeps the
-- game from writing its own over it. Used by everything that
-- hands a quality to a freshly created item.
------------------------------------------------------------
local locked = {} -- item IDs whose quality must not change

-- runs before the game writes a quality and cancels the write
Hook.Patch("drugs.keepQuality", "Barotrauma.Items.Components.Quality", "set_QualityLevel",
    function(component, ptable)
        if locked[component.Item.ID] then ptable.PreventExecution = true end
    end,
    Hook.HookMethodType.Before)

Hook.Add("roundStart", "drugs.lockReset", function() locked = {} end)

local function setQuality(item, quality)
    local id = item.ID
    item.Quality = quality -- first ours, then lock it
    locked[id] = true
    -- the game is done with the item by the next frame
    Timer.NextFrame(function() locked[id] = nil end)
end

return setQuality
