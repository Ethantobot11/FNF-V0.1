function onCreatePost()

    makeLuaSprite('bg2', '', 0, 0)
    setScrollFactor('bg2', 0, 0)
    makeGraphic('bg2', 3840, 2160, '000000')
    addLuaSprite('bg2', true)
    setObjectCamera('bg2', 'hud')
    screenCenter('bg2', 'xy')
    setProperty('bg2.alpha', 1)

    for i = 0, 3 do
        setPropertyFromGroup('playerStrums', i, 'alpha', 0)
        setPropertyFromGroup('opponentStrums', i, 'alpha', 0)
    end

    setPropertyFromClass(
        "openfl.Lib",
        "application.window.title",
        "Friday Night Funkin'"
    )
end


function onStepHit()
    if curStep == 1 then

        doTweenAlpha('fadeOutBlack', 'bg2', 0, 0.01, 'linear')

        for i = 0, 3 do
            setPropertyFromGroup('playerStrums', i, 'alpha', 1)
            setPropertyFromGroup('opponentStrums', i, 'alpha', 1)
        end
    end
end
