function onCreate()
    makeLuaSprite('blackScreen', '', 0, 0)
    makeGraphic('blackScreen', screenWidth, screenHeight, '000000')
    setObjectCamera('blackScreen', 'other')
    setProperty('blackScreen.alpha', 0)
    addLuaSprite('blackScreen', true)
end

function onEvent(name, value1, value2)
    if name == 'Black Screen' then
        local steps = tonumber(value2) or 0
        local targetAlpha = (value1 == 'on') and 1 or 0

        -- convertir steps a segundos
        local duration = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        if duration == 0 then
            setProperty('blackScreen.alpha', targetAlpha)
        else
            doTweenAlpha('blackScreenTween', 'blackScreen', targetAlpha, duration, 'linear')
        end
    end
end
