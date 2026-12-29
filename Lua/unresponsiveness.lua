------------------------------------------------------------
-- UNRESPONSIVENESS: the character does what you
-- pressed a moment ago. Only the input of your own machine is
-- delayed. In multiplayer the client then sends the delayed
-- input to the server, so the server needs nothing.
-- Inventory, menus, chat and camera stay instant.
------------------------------------------------------------
if not CLIENT then return end

local CONFIG = ...

local keyDescriptor = LuaUserData.RegisterType("Barotrauma.Key")
-- which key this object is, private in C#
LuaUserData.MakeFieldAccessible(keyDescriptor, "inputType")

-- keys the character body reacts to, everything else is instant
local DELAYED = {
    InputType.Left, InputType.Right, InputType.Up, InputType.Down,
    InputType.Run, InputType.Crouch, InputType.Ragdoll,
    InputType.Aim, InputType.Shoot, InputType.Use,
    InputType.Select, InputType.Deselect, InputType.Grab, InputType.Attack,
}

local keys = {}  -- history of each delayed key
local aim = {}   -- history of the cursor

-- seconds, 0 means no delay. The worst one counts
local function delay()
    local character = Character.Controlled
    if character == nil or character.IsDead then return 0 end

    local worst = 0
    for _, level in ipairs(CONFIG.unresponsiveness) do
        local affliction = character.CharacterHealth.GetAffliction(level.affliction)
        if affliction ~= nil then
            local fade = math.min(1, affliction.Strength / CONFIG.unresponsivenessFade)
            worst = math.max(worst, level.delay * fade)
        end
    end
    local withdrawal = character.CharacterHealth.GetAffliction("marihuana_withdrawal")
    if withdrawal ~= nil then
        for _, step in ipairs(CONFIG.withdrawalDelay) do
            if withdrawal.Strength >= step.from then
                return math.max(worst, step.delay)
            end
        end
    end
    return worst
end

-- Remember a sample and give back the ones that are old enough
-- by now, oldest first. history.last is the newest one given back
local function pass(history, sample, seconds)
    local now = Timer.GetTime()

    -- nothing was recorded for a while (menu open, new round):
    -- the old samples would come out all at once, drop them
    if history.newest and now - history.newest > 0.2 then
        for i = #history, 1, -1 do history[i] = nil end
        history.last = nil
    end
    history.newest = now

    sample.time = now
    table.insert(history, sample)

    local due = {}
    while history[1] and history[1].time <= now - seconds do
        history.last = table.remove(history, 1)
        table.insert(due, history.last)
    end
    return due
end

local function reset()
    keys = {}
    aim = {}
end

-- runs for your own character only, once per key per game tick (60 a second)
Hook.Patch("Barotrauma.Key", "SetState", {}, function(key)
    local seconds = delay()
    if seconds == 0 then
        if next(keys) ~= nil or next(aim) ~= nil then reset() end
        return
    end

    for index, inputType in ipairs(DELAYED) do
        if key.inputType == inputType then
            keys[index] = keys[index] or {}
            local history = keys[index]
            local due = pass(history, { hit = key.Hit, held = key.Held }, seconds)

            -- a short press must not get lost between two ticks
            local hit = false
            for _, sample in ipairs(due) do hit = hit or sample.hit end

            key.Hit = hit
            key.Held = history.last ~= nil and history.last.held
            return
        end
    end
end, Hook.HookMethodType.After)

-- the cursor aims characters and turrets. It is stored relative
-- to the character, so walking does not drag the old aim behind
Hook.Patch("Barotrauma.Character", "UpdateLocalCursor", function(character)
    local seconds = delay()
    if seconds == 0 or character ~= Character.Controlled then return end

    pass(aim, { offset = character.CursorPosition - character.Position }, seconds)

    -- nothing old enough yet: the aim stays where it was
    local sample = aim.last or aim[1]
    character.CursorPosition = character.Position + sample.offset
end, Hook.HookMethodType.After)

-- The helm reads the mouse and keyboard on its own, so its result
-- is delayed instead: want is where you steer, shown is what the
-- submarine has been told so far
local steeringType = LuaUserData.RegisterType("Barotrauma.Items.Components.Steering")
-- makes the helm send the new value to the server
LuaUserData.MakeFieldAccessible(steeringType, "unsentChanges")

local helm = nil

local function tell(steering, value)
    if steering.SteeringInput == value then return end
    steering.SteeringInput = value
    steering.unsentChanges = true
end

-- hand over what is still on the way, the delay is over
local function letGo()
    if helm and helm.steering.SteeringInput == helm.shown then
        tell(helm.steering, helm.want)
    end
    helm = nil
end

Hook.Patch("Barotrauma.Items.Components.Steering", "UpdateHUDComponentSpecific", function(steering)
    -- someone else changed the course (autopilot, server): start over
    if helm and (helm.steering ~= steering or steering.SteeringInput ~= helm.shown) then
        helm = nil
    end

    if delay() == 0 then
        letGo()
    elseif helm then
        -- the game code builds on what you want, not on the old value
        steering.SteeringInput = helm.want
    else
        local now = steering.SteeringInput
        helm = { steering = steering, want = now, shown = now, history = {} }
    end
end, Hook.HookMethodType.Before)

Hook.Patch("Barotrauma.Items.Components.Steering", "UpdateHUDComponentSpecific", function(steering)
    local seconds = delay()
    if seconds == 0 or not helm then return end

    helm.want = steering.SteeringInput
    pass(helm.history, { value = helm.want }, seconds)
    if helm.history.last then helm.shown = helm.history.last.value end
    tell(steering, helm.shown)
    -- the clamp in C# may have changed it
    helm.shown = steering.SteeringInput
end, Hook.HookMethodType.After)

-- you left the helm before your last input arrived
Hook.Add("think", "drugs.releaseHelm", function()
    if helm and helm.history.newest and Timer.GetTime() - helm.history.newest > 0.1 then
        letGo()
    end
end)
