------------------------------------------------------------
-- WAVES: how fast the picture wobbles in a bad trip. The game
-- moves the screen distortion together with the water, so the
-- water is pushed along a bit more. Only on your own screen,
-- the water surface ripples faster for you too.
------------------------------------------------------------
if not CLIENT then return end

local CONFIG = ...

LuaUserData.RegisterType("Barotrauma.WaterRenderer")
local WaterRenderer = LuaUserData.CreateStatic("Barotrauma.WaterRenderer")

local BADTRIPS = { "marihuana_badtrip", "marihuana_badtrip2", "marihuana_badtrip3" }

local function tripping()
    local character = Character.Controlled
    if character == nil or character.IsDead then return false end

    for _, identifier in ipairs(BADTRIPS) do
        if character.CharacterHealth.GetAffliction(identifier) ~= nil then return true end
    end
    return false
end

Hook.Add("think", "drugs.waves", function()
    if not tripping() or WaterRenderer.Instance == nil then return end

    -- think runs 60 times a second
    local speed = CONFIG.waveSpeed
    WaterRenderer.Instance.ScrollWater(Vector2(speed, speed), 1 / 60)
end)
