-- Optional icon visibility window.
-- Set songToApply to a song folder name (for example 'lost-duo') to use it.
-- Leave it empty so the script does nothing for every other song.
local songToApply = ''
local showIconsAtStep = 7528

local function applies()
    if songToApply == '' then return false end
    local current = getProperty('songName')
    return current ~= nil and string.lower(tostring(current)) == string.lower(songToApply)
end

function onCreatePost()
    if applies() then
        setProperty('iconP1.visible', false)
        setProperty('iconP2.visible', false)
    end
end

function onStepHit()
    if applies() and curStep == showIconsAtStep then
        setProperty('iconP1.visible', true)
        setProperty('iconP2.visible', true)
    end
end
