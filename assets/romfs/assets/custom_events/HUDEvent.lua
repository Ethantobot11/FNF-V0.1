-- Variables para HUD
local hudTargetZoom = 1
local hudCurrentZoom = 1
local hudTweenDuration = 0
local hudTweenStart = 0
local hudStartZoom = 1
local hudTweening = false

function onEvent(name, value1, value2)
    if name == 'HUDEvent' then
        local size = 1
        local duration = 0

        -- Separar value2 por coma: tamaño,duración
        if value2 then
            local s, d = value2:match("([^,]+),([^,]+)")
            if s and d then
                size = tonumber(s) or 1
                duration = tonumber(d) or 0
            else
                size = tonumber(value2) or 1
                duration = 0
            end
        end

        hudTweenDuration = duration
        hudStartZoom = hudCurrentZoom
        hudTweenStart = getSongPosition() / 1000

        if string.lower(value1) == 'on' then
            hudTargetZoom = size
        elseif string.lower(value1) == 'off' then
            hudTargetZoom = 1
        end

        hudTweening = hudTweenDuration > 0

        -- Si duration = 0, aplica instantáneo
        if hudTweenDuration == 0 then hudCurrentZoom = hudTargetZoom end
    end
end

function onUpdatePost(elapsed)
    -- Tween de transición
    if hudTweening then
        local currentTime = getSongPosition() / 1000
        local t = math.min((currentTime - hudTweenStart) / hudTweenDuration, 1)
        hudCurrentZoom = hudStartZoom + (hudTargetZoom - hudStartZoom) * t
        if t >= 1 then hudTweening = false end
    end

    -- Aplicar zoom al HUD, sin tocar X/Y para mantener beats
    setProperty('camHUD.zoom', hudCurrentZoom)
end
