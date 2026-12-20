function onCreatePost()
    -- CREDITS TEXT CREATION
    makeLuaText('Thakx', 'Thanks for everything', 1280, 0, 230)
    setTextFont('Thakx', 'gumball.ttf')
    setTextSize('Thakx', 125)
    setTextAlignment('Thakx', 'center')
    setObjectCamera('Thakx', 'other')
    addLuaText('Thakx')
    setProperty('Thakx.alpha', 0)

    makeLuaText('you', 'See you', 1280, 0, 530)
    setTextFont('you', 'gumball.ttf')
    setTextSize('you', 125)
    setTextAlignment('you', 'center')
    setObjectCamera('you', 'other')
    addLuaText('you')
    setProperty('you.alpha', 0)

    makeLuaText('SongTitle', 'Befallen Brothers', 1280, 0, 230)
    setTextFont('SongTitle', 'gumball.ttf')
    setTextSize('SongTitle', 125)
    setTextAlignment('SongTitle', 'center')
    setObjectCamera('SongTitle', 'other')
    addLuaText('SongTitle')
    setProperty('SongTitle.alpha', 0)

    makeLuaText('Composer', 'a song made by EzzyTheCat', 1280, 0, 360)
    setTextFont('Composer', 'gumball.ttf')
    setTextSize('Composer', 55)
    setTextAlignment('Composer', 'center')
    setObjectCamera('Composer', 'other')
    setProperty('Composer.alpha', 0)
    addLuaText('Composer')

    makeLuaText('Brother', 'Cover By Ethantobot', 1280, 0, 430)
    setTextFont('Brother', 'gumball.ttf')
    setTextSize('Brother', 55)
    setTextAlignment('Brother', 'center')
    setObjectCamera('Brother', 'other')
    setProperty('Brother.alpha', 0)
    addLuaText('Brother')

    makeLuaText('Art', 'Art By Ethantobot/Artjom/AliAlfandy(og sprite base)', 1080, 0, 530)
    setTextFont('Art', 'gumball.ttf')
    setTextSize('Art', 55)
    setTextAlignment('Art', 'center')
    setObjectCamera('Art', 'other')
    setProperty('Art.alpha', 0)
    addLuaText('Art')

    makeLuaSprite('midLine', nil, screenWidth / 2 - 495, 330)
    makeGraphic('midLine', 980, 5, 'FFFFFF')
    setObjectCamera('midLine', 'other')
    setProperty('midLine.alpha', 0)
    addLuaSprite('midLine', true)

    -- ICONS & CUSTOM HEALTH BAR INITIALIZATION
    setProperty('iconP1.alpha', 0)
    setProperty('iconP2.alpha', 0)
    -- Note: icon3 is created in the other script, so we hide it in onSongStart to be safe!
    setProperty('customHb.alpha', 0)
end

function onSongStart()
    -- Ensure texts and icons are hidden when the song officially starts
    setProperty('SongTitle.alpha', 0)
    setProperty('midLine.alpha', 0)
    setProperty('Composer.alpha', 0)
    setProperty('Brother.alpha', 0)
    setProperty('Art.alpha', 0)

    setProperty('iconP1.alpha', 0)
    setProperty('iconP2.alpha', 0)
    setProperty('icon3.alpha', 0) -- Changed from iconP3 to icon3
    setProperty('customHb.alpha', 0)
end

function onStepHit()
    -- START OF SONG CREDITS & ICONS
    if curStep == 120 then
        doTweenAlpha('iconP1', 'iconP1', 1, 0.4, 'linear')
    end

    if curStep == 288 then
        doTweenAlpha('iconP2', 'iconP2', 1, 0.4, 'linear')
    end

    if curStep == 410 then
        -- Move icons out of the way
        doTweenY('iconP1', 'iconP1', -1000, 0.8, 'backInOut')
        doTweenY('iconP2', 'iconP2', -10000, 0.8, 'backInOut')
    end

    if curStep == 416 then
        -- Reveal Icons, Custom HB, and Main Credits (Smooth Fade In)
        setProperty('iconP1.alpha', 1)
        setProperty('iconP2.alpha', 1)
        setProperty('icon3.alpha', 1) -- Changed from iconP3 to icon3
        setProperty('customHb.alpha', 1)
        
        doTweenAlpha('SongTitle', 'SongTitle', 1, 0.6, 'linear')
        doTweenAlpha('midLine', 'midLine', 1, 0.6, 'linear')
        doTweenAlpha('Composer', 'Composer', 1, 0.6, 'linear')
        doTweenAlpha('Brother', 'Brother', 1, 0.6, 'linear')
        doTweenAlpha('Art', 'Art', 1, 0.6, 'linear')
    end

    if curStep == 464 then
        -- Fade out the main credits
        doTweenAlpha('Composer', 'Composer', 0, 0.6, 'linear')
        doTweenAlpha('Brother', 'Brother', 0, 0.6, 'linear')
        doTweenAlpha('Art', 'Art', 0, 0.6, 'linear')
        doTweenAlpha('midLine', 'midLine', 0, 0.6, 'linear')
        doTweenAlpha('SongTitle', 'SongTitle', 0, 0.6, 'linear')
    end

    -- END OF SONG CREDITS
    if curStep == 3296 then
        doTweenAlpha('Thakx', 'Thakx', 1, 0.5, 'linear')
    end

    if curStep == 3312 then
        doTweenAlpha('you', 'you', 1, 0.5, 'linear')
    end
end