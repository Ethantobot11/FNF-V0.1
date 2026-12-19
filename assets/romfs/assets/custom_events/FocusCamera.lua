function z()
    -- Reset camera to default follow
    setProperty('isCameraOnForcedPos', false)
    setProperty('camFollow.x', getMidpointX('camGame') )
    setProperty('camFollow.y', getMidpointY('camGame') )
end

function onEvent(n, v1, v2)
    if n ~= 'FocusCamera' then return end

    cancelTween('moveCameraX')
    cancelTween('moveCameraY')

    if v1 == '' then
        z()
        return
    end

    setProperty('isCameraOnForcedPos', true)
    local data = stringSplit(v1, ',')
    local name = string.lower(data[1])
    local targetX, targetY = 0, 0

    if name == '0' or name == 'bf' or name == 'boyfriend' then
        targetX = getMidpointX('boyfriend') - getProperty('boyfriend.cameraPosition[0]') + getProperty('boyfriendCameraOffset[0]') - 100
        targetY = getMidpointY('boyfriend') + getProperty('boyfriend.cameraPosition[1]') + getProperty('boyfriendCameraOffset[1]') - 100
    elseif name == '1' or name == 'dad' or name == 'opponent' then
        targetX = getMidpointX('dad') + getProperty('dad.cameraPosition[0]') + getProperty('opponentCameraOffset[0]') + 150
        targetY = getMidpointY('dad') + getProperty('dad.cameraPosition[1]') + getProperty('opponentCameraOffset[1]') - 100
    elseif name == '2' or name == 'gf' or name == 'girlfriend' then
        targetX = getMidpointX('gf') + getProperty('gf.cameraPosition[0]') + getProperty('girlfriendCameraOffset[0]')
        targetY = getMidpointY('gf') + getProperty('gf.cameraPosition[1]') + getProperty('girlfriendCameraOffset[1]')
    end

    targetX = targetX + (data[2] and tonumber(data[2]) or 0)
    targetY = targetY + (data[3] and tonumber(data[3]) or 0)

    if v2 == '' or stringSplit(v2, ',')[1] == '0' then
        setProperty('camFollow.x', targetX)
        setProperty('camFollow.y', targetY)
        return
    end

    local tData = stringSplit(v2, ',')
    local dur = stepCrochet * tonumber(tData[1]) / 1000
    local ease = 'smootherStepOut'

    if tData[2] then
        if tData[2] == 'CLASSIC' then
            ease = 'expoOut'
            dur = dur + 1
        elseif tData[2] == 'INSTANT' then
            ease = 'linear'
            dur = 0.001
        else
            ease = tData[2]
        end
    end

    -- Start tweens from current camera position
    local curX = getProperty('camFollow.x')
    local curY = getProperty('camFollow.y')
    setProperty('camFollow.x', curX)
    setProperty('camFollow.y', curY)

    doTweenX('moveCameraX', 'camFollow', targetX, dur, ease)
    doTweenY('moveCameraY', 'camFollow', targetY, dur, ease)
end