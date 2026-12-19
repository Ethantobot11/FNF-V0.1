local textName
local textLine

function onCreatePost()
    initLuaShader('distort')
    local screenW = 1280
    local screenH = 720

    textName = makeLuaText('textName', '', 600, 0, screenH - 160)
    setTextSize('textName', 40)
    setTextAlignment('textName', 'center')
    setTextFont('textName', 'yu-gothic.ttf')
    addLuaText('textName')
    setObjectCamera('textName', 'camOther')
    setProperty('textName.alpha', 0)

    textLine = makeLuaText('textLine', '', 1000, 0, screenH - 110)
    setTextSize('textLine', 32)
    setTextAlignment('textLine', 'center')
    setTextFont('textLine', 'yu-gothic.ttf')
    addLuaText('textLine')
    setObjectCamera('textLine', 'camOther')
    setProperty('textLine.alpha', 0)

end

function onUpdatePost(elapsed)
    if getProperty('textLine.alpha') > 0 then

        setProperty('textLine.x', (1145 - getProperty('textLine.width')) / 1)
        setProperty('textName.x', (950 - getProperty('textName.width')) / 1)
    end
end

function onEvent(name, value1, value2)
    if name == 'PALyrics' then
        local speaker = value1 ~= '' and value1 or '???'
        setTextString('textName', speaker .. ':')
        setTextString('textLine', value2 or '')
        if shadersEnabled then
            setSpriteShader("textName", "distort")
            setShaderFloat("textName", "negativity", 0.0)
            setShaderFloat("textName", "binaryIntensity", getRandomFloat(4, 6))
            ----
            setSpriteShader("textLine", "distort")
            setShaderFloat("textLine", "negativity", 0.0)
            setShaderFloat("textLine", "binaryIntensity", getRandomFloat(4, 6))

        doTweenAlpha('fadeInName', 'textName', 1, 0.6, 'linear')
        doTweenAlpha('fadeInLine', 'textLine', 1, 0.6, 'linear')

        runTimer('fadeOutPALyrics', 2.3)
    end
    end
end

function onStepHit()
    setShaderFloat("textName", "binaryIntensity", getRandomFloat(4, 6))
    setShaderFloat("textLine", "binaryIntensity", getRandomFloat(4, 6))
end

function onTimerCompleted(tag)
    if tag == 'fadeOutPALyrics' then
        doTweenAlpha('fadeOutName', 'textName', 0, 0.6, 'linear')
        doTweenAlpha('fadeOutLine', 'textLine', 0, 0.6, 'linear')
        else
    end
end
