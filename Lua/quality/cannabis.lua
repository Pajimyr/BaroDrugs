------------------------------------------------------------
-- CANNABIS: the game's own quality (yellow stars) always
-- follows the identifier. Both sides know this rule, so it
-- needs no isGuest.
------------------------------------------------------------
local variants = ...

Hook.Add("item.created", "drugs.defaultQuality", function(item)
    local base, quality = variants.of(item)
    if base then item.Quality = quality end
end)

-- the game may write its own quality later (fabricator, console)
Hook.Patch("drugs.minQuality", "Barotrauma.Items.Components.Quality", "set_QualityLevel",
    function(component, ptable)
        local base, quality = variants.of(component.Item)
        if base and component.QualityLevel ~= quality then
            component.QualityLevel = quality
        end
    end,
    Hook.HookMethodType.After)
