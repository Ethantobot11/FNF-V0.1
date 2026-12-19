function onEvent(name, value1, value2)
    if name == 'Move Character Y' then
        local target = tostring(value1):lower()
        local charTag = (target == 'bf' or target == 'boyfriend') and 'boyfriend' or 
                        (target == 'dad' or target == 'opponent') and 'dad' or 
                        (target == 'gf') and 'gf' or value1

        if getProperty(charTag .. '.exists') == nil then return end

        local params = string.split(value2, ',')
        local inputY = params[1] and tonumber(trim(params[1])) or 0
        local steps = params[2] and tonumber(trim(params[2])) or 0

        local duration = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        local currentY = getProperty(charTag .. '.y')
        local finalY = currentY - inputY 

        cancelTween('tweenMoveY' .. charTag)

        if duration == 0 then
            setProperty(charTag .. '.y', finalY)
        else
            doTweenY('tweenMoveY' .. charTag, charTag, finalY, duration, 'quadOut')
        end
    end
end

function trim(s) 
    return s:match("^%s*(.-)%s*$") 
end

function string.split(str, sep)
    local t = {}
    for s in string.gmatch(str, "([^" .. sep .. "]+)") do
        table.insert(t, s)
    end
    return t
end
