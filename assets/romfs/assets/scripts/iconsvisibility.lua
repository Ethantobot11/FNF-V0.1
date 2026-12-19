-- Set the step where icons should reappear
local showIconsAtStep = 7528 -- change this to whatever step you want

function onCreatePost()
    -- Hide both icons at the start
    setProperty('iconP1.visible', false)
    setProperty('iconP2.visible', false)
end

function onStepHit()
    if curStep == showIconsAtStep then
        setProperty('iconP1.visible', false)
        setProperty('iconP2.visible', false)
    end
end
