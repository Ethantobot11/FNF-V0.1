local acc = 0
local INTERVAL = 0.05 -- 20 times per second is plenty for an alpha fix

function onUpdatePost(elapsed)
    acc = acc + (elapsed or 0.016)
    if acc < INTERVAL then return end
    acc = 0

    local count = getProperty('notes.length') or 0
    for i = 0, count - 1 do
        -- Only touch notes that actually exist and are holds.
        if getPropertyFromGroup('notes', i, 'isSustainNote') == true then
            setPropertyFromGroup('notes', i, 'alpha', 1)
        end
    end
end
