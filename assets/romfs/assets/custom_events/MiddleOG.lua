local defaultPos = {
    -- MIDDLESROLL (opponent split + player center)
    {
        92, 204,            -- Opponent LEFT / DOWN
        956, 1068,          -- Opponent UP / RIGHT
        412, 524, 636, 748  -- Player LEFT / DOWN / UP / RIGHT
    },

    -- NORMAL SCROLL
    {
        92, 204, 316, 428,      -- Opponent
        732, 844, 956, 1068     -- Player
    }
}

local optionsChart = {
    {'On', 'on', 'ON', '1', 'y', 'yes'},
    {'Off', 'off', 'OFF', '0', 'n', 'no'}
}

local enabled = false
local middlePref = false

local function stepsToSeconds(steps)
    return (steps * stepCrochet) / 1000
end

function onCreatePost()
    if version >= '0.7' then
        middlePref = getPropertyFromClass('backend.ClientPrefs', 'data.middleScroll')
    else
        middlePref = getPropertyFromClass('ClientPrefs', 'middleScroll')
    end

    enabled = middlePref
end

function onEvent(name, v1, v2)
    if name ~= 'MiddleOG' then return end

    if v2 == '' or v2 == nil then
        v2 = 4
    end

    local time = stepsToSeconds(tonumber(v2))

    -- ON
    for i = 1, #optionsChart[1] do
        if v1 == optionsChart[1][i] then
            enabled = true
        end
    end

    -- OFF
    for i = 1, #optionsChart[2] do
        if v1 == optionsChart[2][i] then
            enabled = false
        end
    end

    -- Toggle
    if v1 == '' or v1 == nil then
        enabled = not enabled
    end

    -- APPLY
    if enabled then
        for i = 0, 7 do
            noteTweenX('mid'..i, i, defaultPos[1][i+1], time, 'cubeInOut')
        end
    else
        for i = 0, 7 do
            noteTweenX('norm'..i, i, defaultPos[2][i+1], time, 'cubeInOut')
        end
    end
end