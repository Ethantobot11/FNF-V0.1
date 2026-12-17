local playerSpacing   = 0   
local opponentSpacing = 0

local playerOffsetX = -640
local playerOffsetY = 0

local opponentOffsetX = 640
local opponentOffsetY = 0


function onCountdownStarted()
    if curStage == "MDPbasement" then
    
    else
        for i = 0,7 do

            -- Tamaño player y oponente
            setProperty('playerStrums.members['..i..'].scale.x', 0.7)
            setProperty('playerStrums.members['..i..'].scale.y', 0.7)

            setProperty('opponentStrums.members['..i..'].scale.x', 0.7)
            setProperty('opponentStrums.members['..i..'].scale.y', 0.7)


            ---------------------------------------------------
            -- ESPACIADO INDIVIDUAL
            ---------------------------------------------------
            setProperty('playerStrums.members['..i..'].x',
                getProperty('playerStrums.members['..i..'].x') - i * playerSpacing + playerOffsetX
            )
            setProperty('playerStrums.members['..i..'].y',
                getProperty('playerStrums.members['..i..'].y') + playerOffsetY
            )

            setProperty('opponentStrums.members['..i..'].x',
                getProperty('opponentStrums.members['..i..'].x') + i * opponentSpacing + opponentOffsetX
            )
            setProperty('opponentStrums.members['..i..'].y',
                getProperty('opponentStrums.members['..i..'].y') + opponentOffsetY
            )
            ---------------------------------------------------


            if middlescroll == true then
                setProperty('playerStrums.members['..i..'].x',
                    getProperty('playerStrums.members['..i..'].x') + 50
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
