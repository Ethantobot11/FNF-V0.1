-- ================= CONFIGURATION =================
local customDrainValues = {
    ['lost-duo'] = 0.06,
    ['broken-bonds'] = 0.06,
    ['welcoming-duo'] = 0.02,
}
local defaultDrain = 0.04

local hbX = 220
local hbY = 620
-- =================================================

local dadHitDrainAmount = 0.02
local songNameLowerCase = ''
local isGfTurn = false
local isLostDuo = false
local enableHealthDrain = true -- Default to true (fallback for 0.6.x)

-- Smooth bop multipliers for notes and sustained holds
local dadBop = 1.0
local bfBop = 1.0

local p1Base, p2Base = 1.0, 1.0
local icon3Ready = false
local gfIconName = nil
local customHbReady = false
local customHbMaskReady = false
local customHbAtlasScale = 1
local lastHbPercent = -1
local idleClock = 0
local idleIndex = 0
local lastIcon3Losing = nil
local lastGfMode = nil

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

local function ensureOrder(tag, order)
    if getObjectOrder(tag) ~= order then
        setObjectOrder(tag, order)
    end
end

-- Avoid crossing the Lua/C++ boundary when nothing changed.
local lastProps = {}
local function setProp(tag, field, value)
    local key = tag .. '.' .. field
    if lastProps[key] == value then return end
    lastProps[key] = value
    setProperty(key, value)
end

local function setIcon3Frame(index)
    if not icon3Ready then return end
    setProperty('icon3.srcX', index * 150)
    setProperty('icon3.srcY', 0)
    setProperty('icon3.srcWidth', 150)
    setProperty('icon3.srcHeight', 150)
    setProperty('icon3.useSrcRect', true)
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
    p1Base = getProperty('iconP1.scale.x') or 1.0
    p2Base = getProperty('iconP2.scale.x') or 1.0
    if isLostDuo then
        -- The custom bar icons looked too small on the 320px bottom screen.
        p1Base = p1Base * 1.6
        p2Base = p2Base * 1.6
    end

    if isLostDuo then
        makeAnimatedLuaSprite('customHb', 'customHealthbar', hbX, hbY)
        local xmlPrefix = detectAtlasPrefix('customHb')

        local okCount = 0
        for i = 0, 40 do
            local percentVal = i * 2.5
            local s = i * 3
            if addAnimationByIndices('customHb', fmtNum(percentVal) .. 'Percent', xmlPrefix, {s, s+1, s+2}, 12, true) then
                okCount = okCount + 1
            end
        end

        customHbReady = okCount > 0
        if customHbReady then
            playAnim('customHb', '50Percent', true)
            setObjectCamera('customHb', 'camHUD')
            addLuaSprite('customHb', true)
            -- The atlas is downscaled during conversion; undo that so the bar
            -- keeps the size it has in Psych (and a bit bigger for the small screen).
            local atlasScale = getProperty('customHb.atlasScale')
            if atlasScale ~= nil and atlasScale > 0 then
                customHbAtlasScale = atlasScale
                scaleObject('customHb', 1.6 / atlasScale, 1.6 / atlasScale)
            end
            -- Re-apply the position now that the sprite belongs to the HUD camera.
            setProperty('customHb.x', hbX)
            setProperty('customHb.y', hbY)
            setProperty('customHb.visible', true)
            setProperty('customHb.alpha', 1)

            -- Second layer containing only the green fill pixels, tinted with
            -- dad's color. This keeps the outline and details intact.
            makeAnimatedLuaSprite('customHbMask', 'customHealthbarMask', hbX, hbY)
            local maskPrefix = detectAtlasPrefix('customHbMask')
            local maskCount = 0
            for i = 0, 40 do
                local percentVal = i * 2.5
                local s = i * 3
                if addAnimationByIndices('customHbMask', fmtNum(percentVal) .. 'Percent', maskPrefix, {s, s+1, s+2}, 12, true) then
                    maskCount = maskCount + 1
                end
            end
            customHbMaskReady = maskCount > 0
            if customHbMaskReady then
                playAnim('customHbMask', '50Percent', true)
                setObjectCamera('customHbMask', 'camHUD')
                addLuaSprite('customHbMask', true)
                local barW = getProperty('customHb.width') * getProperty('customHb.scale.x')
                local maskW = getProperty('customHbMask.width')
                if maskW ~= nil and maskW > 0 then
                    local maskScale = barW / maskW
                    setProperty('customHbMask.scale.x', maskScale)
                    setProperty('customHbMask.scale.y', maskScale)
                end
                setProperty('customHbMask.x', hbX)
                setProperty('customHbMask.y', hbY)
                setProperty('customHbMask.visible', true)
                setProperty('customHbMask.alpha', 1)
            end

            -- The custom bar replaces the default one on the 3DS HUD.
            setProperty('healthBarBg.visible', false)
            setProperty('healthBarDad.visible', false)
            setProperty('healthBarBf.visible', false)
            updateHealthBarColors()
        else
            removeLuaSprite('customHb', true)
        end
    end

    if not hideHud then
        gfIconName = getProperty('gf.healthIcon')
        makeAnimatedLuaSprite('icon3', nil, hbX, hbY)
        loadGraphic('icon3', 'icons/icon-' .. gfIconName, 150)
        setObjectCamera('icon3', 'hud')
        addLuaSprite('icon3', true)
        icon3Ready = true
    end
end

function updateHealthBarColors()
    if not customHbReady then return end
    local activeGfMode = getProperty('gfSection') or isGfTurn
    local activeChar = activeGfMode and 'gf' or 'dad'
    -- Shaders are not available on 3DS, but tinting the sprite color works.
    local col = getProperty(activeChar .. '.healthColor')
    if col == nil then
        local r, g, b = getHealthbarColor(activeChar)
        col = 0xFF000000 | (math.floor(r * 255) << 16) | (math.floor(g * 255) << 8) | math.floor(b * 255)
    end
    setProperty('customHb.tintStrength', -1)
    if customHbMaskReady then
        setProperty('customHbMask.color', col)
        setProperty('customHbMask.tintStrength', 1)
    end
    setProperty('healthBarDad.color', col)
end

local icon3Check = 0
function onUpdatePost(elapsed)
    -- During the game-over substate the active instance is no longer the
    -- PlayState, so the HUD objects don't exist anymore.
    if getProperty('iconP2.x') == nil then return end

    -- The engine rewrites iconP1/iconP2 visibility and positions every frame,
    -- so those must be set directly (the setProp cache would skip them).
    setProperty('iconP1.visible', true)
    setProperty('iconP2.visible', true)
    if icon3Ready then
        setProp('icon3', 'visible', true)
        -- The GF icon rarely changes: checking it 4x per second is enough.
        icon3Check = icon3Check + (elapsed or 0.016)
        if icon3Check >= 0.25 then
            icon3Check = 0
            local currentGfIcon = getProperty('gf.healthIcon')
            if currentGfIcon ~= nil and currentGfIcon ~= gfIconName then
                gfIconName = currentGfIcon
                loadGraphic('icon3', 'icons/icon-' .. gfIconName, 150)
            end
        end
    end

    dadBop = math.max(1.0, dadBop - (elapsed * 9))
    bfBop = math.max(1.0, bfBop - (elapsed * 9))

    local activeGfMode = getProperty('gfSection') or isGfTurn
    local p2Scale = p2Base * dadBop
    local p1Scale = p1Base * bfBop

    -- Apply the bop from the captured base scale so it can never drift.
    setProp('iconP2.scale', 'x', p2Scale)
    setProp('iconP2.scale', 'y', p2Scale)
    setProp('iconP1.scale', 'x', p1Scale)
    setProp('iconP1.scale', 'y', p1Scale)

    local iconScaleSub = activeGfMode and 0.05 or 0.15
    if icon3Ready then
        local icon3Scale = math.max(0.01, p2Scale - iconScaleSub)
        setProp('icon3.scale', 'x', icon3Scale)
        setProp('icon3.scale', 'y', icon3Scale)
        setProp('icon3', 'angle', getProperty('iconP2.angle'))
    end

    if isLostDuo then
        if customHbReady then
            ensureOrder('customHb', 1)
            if customHbMaskReady then ensureOrder('customHbMask', 2) end
            local hp = getProperty('health')
            if hp == nil then hp = 1 end
            local rawPercent = (hp / 2.0) * 100
            local healthPercent = math.max(0, math.min(100, 100.0 - rawPercent))
            local snappedPercent = math.floor((healthPercent / 2.5) + 0.5) * 2.5
            snappedPercent = math.max(0, math.min(100, snappedPercent))
            if snappedPercent ~= lastHbPercent then
                lastHbPercent = snappedPercent
                idleClock = 0
                idleIndex = 0
                local animName = fmtNum(snappedPercent) .. 'Percent'
                playAnim('customHb', animName, false)
                if customHbMaskReady then playAnim('customHbMask', animName, false) end
            else
                -- Pibby-style idle: keep cycling near frames so the bar is
                -- never frozen on a single animation.
                idleClock = idleClock + (elapsed or 0.016)
                if idleClock >= 0.15 then
                    idleClock = 0
                    idleIndex = (idleIndex % 3) + 1
                    local shimmer = math.max(0, math.min(100, snappedPercent + (idleIndex - 2) * 2.5))
                    local animName = fmtNum(shimmer) .. 'Percent'
                    playAnim('customHb', animName, false)
                    if customHbMaskReady then playAnim('customHbMask', animName, false) end
                end
            end

            -- Animated bop: pulse the bar (and its mask) with the icon bop.
            local pulse = 1 + (dadBop - 1) * 0.2
            scaleObject('customHb', 1.6 * pulse / customHbAtlasScale, 1.6 * pulse / customHbAtlasScale)
            if customHbMaskReady then
                local maskW = getProperty('customHbMask.width')
                if maskW ~= nil and maskW > 0 then
                    local barW = getProperty('customHb.width') * getProperty('customHb.scale.x')
                    setProperty('customHbMask.scale.x', barW / maskW)
                    setProperty('customHbMask.scale.y', barW / maskW)
                end
            end
        end

        -- Same placement as the original Psych script.
        if activeGfMode then
            if icon3Ready then
                setProp('icon3', 'x', hbX - 30)
                setProp('icon3', 'y', hbY - 65)
                ensureOrder('icon3', 60)
            end
            setProperty('iconP2.x', hbX - 95)
            setProperty('iconP2.y', hbY - 90)
            ensureOrder('iconP2', 61)
        else
            setProperty('iconP2.x', hbX - 60)
            setProperty('iconP2.y', hbY - 65)
            ensureOrder('iconP2', 61)
            if icon3Ready then
                setProp('icon3', 'x', hbX - 85)
                setProp('icon3', 'y', hbY - 85)
                ensureOrder('icon3', 60)
            end
        end

        setProperty('iconP1.x', hbX + 380)
        setProperty('iconP1.y', hbY - 55)
        ensureOrder('iconP1', 62)

        if activeGfMode ~= lastGfMode then
            lastGfMode = activeGfMode
            updateHealthBarColors()
        end
    else
        -- Leave the icons in their creation order (after the health bar).
        if icon3Ready then
            setProp('icon3', 'x', getProperty('iconP2.x') - 105)
            setProp('icon3', 'y', getProperty('iconP2.y') - 25)
        end
    end

    if icon3Ready then
        local losing = getProperty('health') > 1.6
        if losing ~= lastIcon3Losing then
            lastIcon3Losing = losing
            setIcon3Frame(losing and 1 or 0)
        end
    end
end

local function applyHealthDrain()
    if enableHealthDrain ~= true then return end
    local h = getProperty('health')
    if h ~= nil and h > 0.2 then
        setProperty('health', math.max(0.2, h - dadHitDrainAmount))
    end
end

function goodNoteHit(id, noteData, noteType, isSustainNote)
    local isGf = (mustHitSection and (noteType == 'GF Sing' or noteType == 'Girlfriend Sing')) or getProperty('gfSection') == true
    if isGf then
        isGfTurn = true
        updateHealthBarColors()
        -- GF-section notes drain health as well.
        applyHealthDrain()
    end
    bfBop = isSustainNote and 1.25 or 1.35
end

function opponentNoteHit(id, noteData, noteType, isSustainNote)
    local isGfSinging = (noteType == 'GF Sing' or noteType == 'Girlfriend Sing' or getProperty('gfSection') == true or getProperty('dad.curCharacter') == 'gf')
    if isGfSinging then
        isGfTurn = true
        updateHealthBarColors()
    elseif not mustHitSection and isGfTurn then
        isGfTurn = false
        updateHealthBarColors()
    end

    -- Dad and GF opponent notes both drain health.
    applyHealthDrain()
    dadBop = isSustainNote and 1.25 or 1.35
end
