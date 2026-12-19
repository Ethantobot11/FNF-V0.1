local UpperBarY = 0
local LowerBarY = 0

local function stepsToSeconds(steps)
    return (steps * stepCrochet) / 1000
end

function onCreatePost()
    makeLuaSprite('UpperBar', '', -200, -400)
    makeGraphic('UpperBar', 2000, 400, '000000')
    setObjectCamera('UpperBar', 'camOther')
    addLuaSprite('UpperBar', false)

    makeLuaSprite('LowerBar', '', -200, screenHeight)
    makeGraphic('LowerBar', 2000, 400, '000000')
    setObjectCamera('LowerBar', 'camOther')
    addLuaSprite('LowerBar', false)

    UpperBarY = getProperty('UpperBar.y')
    LowerBarY = getProperty('LowerBar.y')
end

function onEvent(name, value1, value2)
    if name ~= 'Cinematics (All)' then return end

    local Distance = tonumber(value2) or 0

    local steps = tonumber(value1)
    if steps == nil then steps = 6 end

    local time = 0
    if steps > 0 then
        time = stepsToSeconds(steps)
    end

    if Distance > 0 then
        if time == 0 then
            setProperty('UpperBar.y', UpperBarY + Distance)
            setProperty('LowerBar.y', LowerBarY - Distance)
        else
            doTweenY('CineUp', 'UpperBar', UpperBarY + Distance, time, 'QuadOut')
            doTweenY('CineDown', 'LowerBar', LowerBarY - Distance, time, 'QuadOut')
        end
    else
        if time == 0 then
            setProperty('UpperBar.y', UpperBarY)
            setProperty('LowerBar.y', LowerBarY)
        else
            doTweenY('CineUp', 'UpperBar', UpperBarY, time, 'QuadIn')
            doTweenY('CineDown', 'LowerBar', LowerBarY, time, 'QuadIn')
        end
    end
end