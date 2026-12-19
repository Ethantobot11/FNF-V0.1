function onEvent(name, value1, value2)
    if name ~= 'Move Strums X' then return end

    local mode = tonumber(value1) or 0

    -- value2: "distance,steps"
    local split = stringSplit(value2, ',')
    local amount = tonumber(split[1]) or 0
    local steps = tonumber(split[2]) or 0

    local time = (steps == 0) and 0 or (steps * stepCrochet / 1000)

    if mode == 0 or mode == 1 then
        for i = 0, 3 do
            local x = getPropertyFromGroup('opponentStrums', i, 'x') + amount
            if time <= 0 then
                setPropertyFromGroup('opponentStrums', i, 'x', x)
            else
                noteTweenX('oppMoveX'..i, i, x, time, 'quadOut')
            end
        end
    end

    if mode == 0 or mode == 2 then
        for i = 0, 3 do
            local id = i + 4
            local x = getPropertyFromGroup('playerStrums', i, 'x') + amount
            if time <= 0 then
                setPropertyFromGroup('playerStrums', i, 'x', x)
            else
                noteTweenX('plyMoveX'..i, id, x, time, 'quadOut')
            end
        end
    end
end
