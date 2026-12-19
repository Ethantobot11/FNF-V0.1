-- ================= CONFIGURATION =================
local customDrainValues = {
    ['lost-duo'] = 0.03,
    ['broken-bonds'] = 0.03,
    ['welcoming-duo'] = 0.01,
}
local defaultDrain = 0.02

local hbX = 400
local hbY = 610
-- =================================================

local dadHitDrainAmount = 0.02
local songNameLowerCase = ''
local isGfTurn = false
local isLostDuo = false
local enableHealthDrain = true -- Default to true (fallback for 0.6.x)

-- Smooth bop multipliers for notes and sustained holds
local dadBop = 1.0
local bfBop = 1.0

local function fmtNum(v)
    if v == nil then return "0" end
    if math.floor(v) == v then return string.format("%d", v) end
    return tostring(v)
end

local function getSongName()
    if song ~= nil then return tostring(song) end
    local ok, val = pcall(function() return getProperty('SONG.song') end)
    if ok and val ~= nil then return tostring(val) end
    ok, val = pcall(function() return getProperty('songName') end)
    if ok and val ~= nil then return tostring(val) end
    return "unknown"
end

local function detectAtlasPrefix(spriteTag)
    for _, p in ipairs({ 'customHealthbar', 'healthbar', 'icon', 'pibby' }) do
        if addAnimationByIndices(spriteTag, '__probe', p, {0}, 12, false) then
            return p
        end
    end
    return 'healthbar'
end

local function getHealthbarColor(character)
    local colors = getProperty(character .. '.healthbar_colors')
    if colors ~= nil and type(colors) == 'table' and #colors >= 3 then
        return colors[1]/255, colors[2]/255, colors[3]/255
    end
    colors = getProperty(character .. '.healthColorArray')
    if colors ~= nil and type(colors) == 'table' and #colors >= 3 then
        return colors[1]/255, colors[2]/255, colors[3]/255
    end
    if character == 'gf' then return 1.0, 0.6, 0.16 else return 0.19, 0.69, 0.83 end
end

function onCreate()
    songNameLowerCase = string.lower(getSongName())
    local cleanName = string.gsub(songNameLowerCase, '[-_ ]', '')
    isLostDuo = (cleanName == 'lostduo' or cleanName == 'brokenbonds')

    -- Safely read the mod setting (Psych Engine 0.7.x compatible, with 0.6.x fallback)
    local ok, val = pcall(function() return getSetting('enableHealthDrain') end)
    if ok and val ~= nil then
        -- Handle both boolean and string representations to prevent truthy string bugs
        if type(val) == "boolean" then
            enableHealthDrain = val
        elseif type(val) == "string" then
            enableHealthDrain = (val:lower() == "true")
        else
            enableHealthDrain = true
        end
    else
        -- Fallback for 0.6.x where getSetting might not exist or fail
        enableHealthDrain = true
    end
    
    -- Debug print so you can verify in the console what the game is actually reading
    debugPrint("[Mod Settings] Health Drain Enabled: " .. tostring(enableHealthDrain))

    local configuredDrain = defaultDrain
    for songKey, drainVal in pairs(customDrainValues) do
        if cleanName == string.gsub(string.lower(songKey), '[-_ ]', '') then
            configuredDrain = drainVal
            break
        end
    end
    dadHitDrainAmount = (configuredDrain > 0.2) and 0.2 or configuredDrain
end

function onCreatePost()
    if isLostDuo then
        debugPrint("Loading CUSTOM Health Bar...")
        setProperty('healthBar.visible', false)
        setProperty('healthBarBG.visible', false)
        setProperty('healthBar.bg.visible', false)

        makeAnimatedLuaSprite('customHb', 'customHealthbar', hbX, hbY, 'sparrow')
        local xmlPrefix = detectAtlasPrefix('customHb')

        local okCount = 0
        for i = 0, 40 do
            local percentVal = i * 2.5
            local s = i * 3
            if addAnimationByIndices('customHb', fmtNum(percentVal) .. 'Percent', xmlPrefix, {s, s+1, s+2}, 12, true) then
                okCount = okCount + 1
            end
        end

        playAnim('customHb', '50Percent', true)
        setObjectCamera('customHb', 'camHUD')
        addLuaSprite('customHb', true)
        setSpriteShader('customHb', 'healthColorSwap')
    end

    if not hideHud then
        local gfIconPath = 'icons/icon-' .. getProperty('gf.healthIcon')
        makeAnimatedLuaSprite('icon3', nil, hbX, hbY)
        loadGraphic('icon3', gfIconPath, 150)
        addAnimation('icon3', 'normal', {0}, 0, false)
        addAnimation('icon3', 'losing', {1}, 0, false)
        playAnim('icon3', 'normal', true)
        addLuaSprite('icon3', true)
        setObjectCamera('icon3', 'hud')
    end

    if isLostDuo then
        updateHealthBarColors()
    end
end

function updateHealthBarColors()
    if not isLostDuo then return end
    local activeGfMode = getProperty('gfSection') or isGfTurn
    local activeChar = activeGfMode and 'gf' or 'dad'
    local r, g, b = getHealthbarColor(activeChar)
    setShaderFloat('customHb', 'targetColorR', r)
    setShaderFloat('customHb', 'targetColorG', g)
    setShaderFloat('customHb', 'targetColorB', b)
end

function onUpdatePost(elapsed)
    setProperty('iconP1.visible', true)
    setProperty('iconP2.visible', true)
    if not hideHud then setProperty('icon3.visible', true) end

    dadBop = math.max(1.0, dadBop - (elapsed * 9))
    bfBop = math.max(1.0, bfBop - (elapsed * 9))

    local activeGfMode = getProperty('gfSection') or isGfTurn

    if isLostDuo then
        setObjectOrder('customHb', 50)
        setObjectOrder('iconP1',   60)
        
        local iconScaleSub = activeGfMode and 0.05 or 0.15

        setProperty('icon3.scale.x', getProperty('iconP2.scale.x') - iconScaleSub)
        setProperty('icon3.scale.y', getProperty('iconP2.scale.y') - iconScaleSub)
        setProperty('icon3.angle', getProperty('iconP2.angle')) 

        local rawPercent = (getProperty('health') / 2.0) * 100
        local healthPercent = math.max(0, math.min(100, 100.0 - rawPercent))
        local snappedPercent = math.floor((healthPercent / 2.5) + 0.5) * 2.5
        snappedPercent = math.max(0, math.min(100, snappedPercent))
        playAnim('customHb', fmtNum(snappedPercent) .. 'Percent', false)

        if activeGfMode then
            setProperty('icon3.x', hbX - 30)
            setProperty('icon3.y', hbY - 65)
            setObjectOrder('icon3', 50)  
            
            setProperty('iconP2.x', hbX - 95)
            setProperty('iconP2.y', hbY - 90)
            setObjectOrder('iconP2', 70)
        else
            setProperty('iconP2.x', hbX - 60)
            setProperty('iconP2.y', hbY - 65)
            setObjectOrder('iconP2', 50)

            setProperty('icon3.x', hbX - 85)
            setProperty('icon3.y', hbY - 85)
            setObjectOrder('icon3', 70)  
        end

        setProperty('iconP1.x', hbX + 380)
        setProperty('iconP1.y', hbY - 55)
        updateHealthBarColors()
    else
        setObjectOrder('iconP2', 2)
        setObjectOrder('iconP1', 2)
        setObjectOrder('icon3',  3)

        if activeGfMode then
            setProperty('icon3.x', getProperty('iconP2.x') - 105)
            setProperty('icon3.y', getProperty('iconP2.y') -25)
            setProperty('iconP2.x', getProperty('iconP2.x'))
        else
            setProperty('icon3.x', getProperty('iconP2.x') - 105)
            setProperty('icon3.y', getProperty('iconP2.y') -25)
        end
    end

    local p2ScaleX = getProperty('iconP2.scale.x')
    local p2ScaleY = getProperty('iconP2.scale.y')
    if p2ScaleX ~= nil and p2ScaleX > 0 then
        setProperty('iconP2.scale.x', p2ScaleX * dadBop)
        setProperty('iconP2.scale.y', p2ScaleY * dadBop)
        setProperty('icon3.scale.x', p2ScaleX * dadBop)
        setProperty('icon3.scale.y', p2ScaleY * dadBop)
    end

    local p1ScaleX = getProperty('iconP1.scale.x')
    local p1ScaleY = getProperty('iconP1.scale.y')
    if p1ScaleX ~= nil and p1ScaleX > 0 then
        setProperty('iconP1.scale.x', p1ScaleX * bfBop)
        setProperty('iconP1.scale.y', p1ScaleY * bfBop)
    end

    local currentHealth = getProperty('health')
    if currentHealth > 1.6 then
        playAnim('icon3', 'losing', true)
    else
        playAnim('icon3', 'normal', true)
    end
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
    if mustHitSection and (noteType == 'GF Sing' or noteType == 'Girlfriend Sing') then
        isGfTurn = true
        updateHealthBarColors()
    end
    bfBop = isSustainNote and 1.25 or 1.35
end

function opponentNoteHit(id, noteData, noteType, isSustainNote)
    local isGfSinging = (noteType == 'GF Sing' or noteType == 'Girlfriend Sing' or getProperty('dad.curCharacter') == 'gf')
    if isGfSinging then
        isGfTurn = true
        updateHealthBarColors()
    elseif not mustHitSection and isGfTurn then
        isGfTurn = false
        updateHealthBarColors()
    end

    -- STRICT check: ONLY apply health drain if the setting is EXPLICITLY true
    if enableHealthDrain == true then
        if getProperty('health') > 0.2 then
            setProperty('health', math.max(0.2, getProperty('health') - dadHitDrainAmount))
        end
    end

    dadBop = isSustainNote and 1.25 or 1.35
end