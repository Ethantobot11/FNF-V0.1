local playerSpacing   = 0   
local opponentSpacing = 0

local playerOffsetX = -640
local playerOffsetY = 0

local opponentOffsetX = 640
local opponentOffsetY = 0


function onCountdownStarted()
    if curStage == "MDPbasement" then
    
    else
        -- Both groups only have 4 members on the 3DS port.
        for i = 0,3 do
            local p = 'playerStrums.members['..i..']'
            local o = 'opponentStrums.members['..i..']'

            -- Tamaño player y oponente
            setProperty(p..'.scale.x', 0.7)
            setProperty(p..'.scale.y', 0.7)

            setProperty(o..'.scale.x', 0.7)
            setProperty(o..'.scale.y', 0.7)


            ---------------------------------------------------
            -- ESPACIADO INDIVIDUAL
            ---------------------------------------------------
            setProperty(p..'.x',
                getProperty(p..'.x') - i * playerSpacing + playerOffsetX
            )
            setProperty(p..'.y',
                getProperty(p..'.y') + playerOffsetY
            )

            setProperty(o..'.x',
                getProperty(o..'.x') + i * opponentSpacing + opponentOffsetX
            )
            setProperty(o..'.y',
                getProperty(o..'.y') + opponentOffsetY
            )
            ---------------------------------------------------


            if middlescroll == true then
                setProperty(p..'.x',
                    getProperty(p..'.x') + 50
                )
            end
        end
    end
end



function onSpawnNote(i, d, t, sustain)
    if sustain then
        setPropertyFromGroup('notes', i, 'scale.x', 0.7)
        setPropertyFromGroup('unspawnNotes', i, 'scale.x', 0.7)
    else
        setPropertyFromGroup('notes', i, 'scale.x', 0.7)
        setPropertyFromGroup('unspawnNotes', i, 'scale.x', 0.7)
        setPropertyFromGroup('notes', i, 'scale.y', 0.7)
        setPropertyFromGroup('unspawnNotes', i, 'scale.y', 0.7)
    end
end
