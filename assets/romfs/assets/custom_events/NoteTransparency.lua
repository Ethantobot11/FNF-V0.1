function onEvent(name, value1, value2)
    if name == 'NoteTransparency' then
        local mode = tonumber(value1)
        if mode == nil then return end

        local data = {}
        for v in string.gmatch(value2, "[^,]+") do
            table.insert(data, tonumber(v))
        end

        local alpha = data[1]
        local steps = data[2] or 0
        if alpha == nil then return end

        local time = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        if mode == 1 or mode == 2 then
            local start = (mode == 1) and 4 or 0
            local finish = 7
            for i = start, finish do
                if time == 0 then
                    setPropertyFromGroup('strumLineNotes', i, 'alpha', alpha)
                else
                    noteTweenAlpha('strum'..i, i, alpha, time, 'linear')
                end
            end
        end

        if mode == 0 or mode == 2 then
            local start = 0
            local finish = (mode == 0) and 3 or 7
            for i = start, finish do
                if time == 0 then
                    setPropertyFromGroup('strumLineNotes', i, 'alpha', alpha)
                else
                    noteTweenAlpha('strum'..i, i, alpha, time, 'linear')
                end
            end
        end

        for i = 0, getProperty('notes.length')-1 do
            local mustPress = getPropertyFromGroup('notes', i, 'mustPress')
            if mode == 2 or (mode == 1 and mustPress) or (mode == 0 and not mustPress) then
                setPropertyFromGroup('notes', i, 'alpha', alpha)
            end
        end

        if mode == 0 or mode == 2 then
            for i = 0, (mode == 0 and 3 or 7) do
                local i_s = tostring(i)
                if luaSpriteExists(i_s) then
                    setProperty(i_s..'.alpha', alpha)
                end
            end
        end

        if mode == 1 then
            for i = 4, 7 do
                local i_s = tostring(i)
                if luaSpriteExists(i_s) then
                    setProperty(i_s..'.alpha', alpha)
                end
            end
        end
    end
end
