------------------------------------------------------------
-- ICON: custom picture above the head and at the screen edge.
-- The game has one icon for all stores, so we hide the dealer from it
-- just before drawing (Before) and draw our own after (After).
------------------------------------------------------------
local DEALERS, modPath = ...

if not CLIENT then return end

local InteractionType = LuaUserData.CreateEnumTable("Barotrauma.CampaignMode+InteractionType")

local icons = {}
for dealerId, dealer in pairs(DEALERS) do
    icons[dealerId] = Sprite(modPath .. dealer.icon, Vector2(0.5, 0.5))
end

local function iconOf(character)
    return icons[character.MerchantIdentifier.Value]
end

local function colorOf(character)
    return DEALERS[character.MerchantIdentifier.Value].color
end

------------------------------------------------------------
-- Bubble above the head (same place and rules as the game).
------------------------------------------------------------
Hook.Patch("drugs.bubbleHide", "Barotrauma.Character", "DrawFront",
    function(npc, ptable)
        if iconOf(npc) then npc.CampaignInteractionType = InteractionType.None end
    end,
    Hook.HookMethodType.Before)

Hook.Patch("drugs.bubbleDraw", "Barotrauma.Character", "DrawFront",
    function(npc, ptable)
        local icon = iconOf(npc)
        if not icon then return end
        npc.CampaignInteractionType = InteractionType.Store

        local player = Character.Controlled
        if player == nil or npc.IsDead then return end
        if npc == player.FocusedCharacter or not player.CanSeeTarget(npc) then return end

        local head = npc.AnimController.GetLimb(LimbType.Head).body.DrawPosition
        local pos = Vector2(head.X - 35, -head.Y - 25)
        local scale = (30 / 64 / ptable["cam"].Zoom) * GUI.Scale
        icon.Draw(ptable["spriteBatch"], pos, colorOf(npc), 0, scale)
    end,
    Hook.HookMethodType.After)

------------------------------------------------------------
-- Arrow icon at the screen edge. GUI.DrawIndicator is the
-- game's own function, so it fades in with distance for us.
------------------------------------------------------------
local hidden = {}

Hook.Patch("drugs.hudHide", "Barotrauma.CharacterHUD", "Draw",
    function(_, ptable)
        hidden = {}
        for _, npc in pairs(Character.CharacterList) do
            if iconOf(npc) then
                npc.CampaignInteractionType = InteractionType.None
                table.insert(hidden, npc)
            end
        end
    end,
    Hook.HookMethodType.Before)

Hook.Patch("drugs.hudDraw", "Barotrauma.CharacterHUD", "Draw",
    function(_, ptable)
        local player = Character.Controlled

        for _, npc in ipairs(hidden) do
            npc.CampaignInteractionType = InteractionType.Store

            if player ~= nil and not npc.IsDead and not npc.IsIncapacitated then
                -- closer than this the edge icon is invisible
                local hideDistance = 100
                if npc.CurrentHull == player.CurrentHull then hideDistance = 500 end

                -- far dealers are more transparent (1000 = full, 3000 = 30 %)
                local distance = Vector2.Distance(player.WorldPosition, npc.WorldPosition)
                local farness = math.max(0, math.min(1, (distance - 1000) / 2000))
                local color = colorOf(npc) * (1 - 0.7 * farness)

                GUI.DrawIndicator(ptable["spriteBatch"], npc.DrawPosition, ptable["cam"],
                    hideDistance, iconOf(npc), color, true, 0.6)
            end
        end
    end,
    Hook.HookMethodType.After)
