local image2 = ''

function onEvent(name, value1, value2)

    if name == "Image Fade Out" then
        image2 = tostring(value1)
        local steps = tonumber(value2) or 0

        local time2 = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        if time2 == 0 then
            setProperty('newImg'..image2..'.alpha', 0)
            removeLuaSprite('newImg'..image2, true)
        else
            doTweenAlpha('disappearing'..image2, 'newImg'..image2, 0, time2, 'linear')
        end
    end
end

function onTweenCompleted(tag)
    if tag == 'disappearing'..image2 then
        removeLuaSprite('newImg'..image2, true)
    end
end
