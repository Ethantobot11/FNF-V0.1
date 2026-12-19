function onEvent(name, value1, value2)

    if name == "Image Fade In" then
        local image = tostring(value1)
        local steps = tonumber(value2) or 0

        local time = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        makeLuaSprite('newImg'..image, image, 0, 0)
        setObjectCamera('newImg'..image, 'hud')
        setProperty('newImg'..image..'.alpha', 0)
        addLuaSprite('newImg'..image)

        if time == 0 then
            setProperty('newImg'..image..'.alpha', 1)
        else
            doTweenAlpha('appearing'..image, 'newImg'..image, 1, time, 'linear')
        end
    end
end
