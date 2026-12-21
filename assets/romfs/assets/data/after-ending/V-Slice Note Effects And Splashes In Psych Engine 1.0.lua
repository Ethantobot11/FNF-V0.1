frameRate = 24
noteR = {0, 7}
colors = {"Purple", "Blue", "Green", "Red", "Purple", "Blue", "Green", "Red"}
HSpashes = {}

local holdOffsetX = -110
local holdOffsetY = -101
local holdScale = 0.95

function onCreate()
    if not getPropertyFromClass('states.PlayState', 'isPixelStage') then
        for i = noteR[1], noteR[2], 1 do
            local i_s = tostring(i)
            makeAnimatedLuaSprite(i_s, "HoldNoteEffect/holdCover"..colors[i+1])
            setObjectCamera(i_s, "hud")
            addAnimationByPrefix(i_s, i_s, "holdCover"..colors[i+1], frameRate, true)
            addAnimationByPrefix(i_s, i_s.."p", "holdCoverEnd"..colors[i+1], frameRate, false)
            addLuaSprite(i_s, true)
            setProperty(i_s..".visible", false)
            HSpashes["note"..i_s] = {isPlaying=false, Boom=false, visible=false}
        end
    end
end

function goodNoteHit(membersIndex, noteData, noteType, isSustainNote)
    for i = noteR[1], noteR[2], 1 do
        if i > 3 then
            if noteData == (i-4) and isSustainNote then
                local i_s = tostring(i)
                setProperty(i_s..".visible", true)
                HSpashes["note"..i_s]["visible"] = true
                runTimer(i_s, stepCrochet/1000)
                setObjectOrder(i_s, 99)
                if not HSpashes["note"..i_s]["isPlaying"] then
                    playAnim(i_s, i_s)
                    HSpashes["note"..i_s]["isPlaying"] = true
                end
            end
        end
    end
end

function opponentNoteHit(membersIndex, noteData, noteType, isSustainNote)
    for i = noteR[1], noteR[2], 1 do
        if i < 4 then
            if noteData == (i) and isSustainNote then
                local i_s = tostring(i)
                setObjectOrder(i_s, 99)
                setProperty(i_s..".visible", true)
                HSpashes["note"..i_s]["visible"] = true
                runTimer(i_s, stepCrochet/1000)
                if not HSpashes["note"..i_s]["isPlaying"] then
                    playAnim(i_s, i_s)
                    HSpashes["note"..i_s]["isPlaying"] = true
                end
            end
        end
    end
end

function onTimerCompleted(tag)
    for i = noteR[1], noteR[2], 1 do
        local i_s = tostring(i)
        if tag == i_s then
            setObjectOrder(i_s, 99)
            HSpashes["note"..i_s]["isPlaying"] = false
            HSpashes["note"..i_s]["Boom"] = true
            if i > 3 then
                playAnim(i_s, i_s.."p")
            else
                setProperty(i_s..".visible", false)
                HSpashes["note"..i_s]["visible"] = false
                HSpashes["note"..i_s]["Boom"] = false
            end
        end
    end
end

function onUpdatePost()
    for i = noteR[1], noteR[2], 1 do
        local i_s = tostring(i)
        local effect = HSpashes["note"..i_s]
        if effect ~= nil and effect.visible then
            setProperty(i_s..'.x', ni(i, "x") + holdOffsetX)
            setProperty(i_s..'.y', ni(i, "y") + holdOffsetY)

            setProperty(i_s..'.scale.x', holdScale)
            setProperty(i_s..'.scale.y', holdScale)

            if effect.Boom then
                if getProperty(i_s..'.animation.curAnim.finished') then
                    setProperty(i_s..".visible", false)
                    effect.Boom = false
                    effect.visible = false
                end
            end
        end
    end
end

function ni(note, info)
    return getPropertyFromGroup('strumLineNotes', note, info)
end
