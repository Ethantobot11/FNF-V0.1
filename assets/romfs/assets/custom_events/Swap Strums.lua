defaultDadX = {}
defaultDadY = {}
defaultBFx = {}
defaultBFy = {}

function onCreatePost()
	for i = 0,3 do
		defaultDadX[i] = getPropertyFromGroup('opponentStrums', i, 'x')
		defaultDadY[i] = getPropertyFromGroup('opponentStrums', i, 'y')

		defaultBFx[i] = getPropertyFromGroup('playerStrums', i, 'x')
		defaultBFy[i] = getPropertyFromGroup('playerStrums', i, 'y')
	end
end

function onEvent(name, value1, value2)
	if name == 'Swap Strums' then

		local steps = tonumber(value2) or 0
		local duration = (steps == 0) and 0 or (steps * stepCrochet / 1000)

		if value1 == 'on' then
			for i = 0,3 do
				noteTweenX('dadSwapX'..i, i, defaultBFx[i], duration, 'quadInOut')
				noteTweenY('dadSwapY'..i, i, defaultBFy[i], duration, 'quadInOut')

				noteTweenX('bfSwapX'..i, i+4, defaultDadX[i], duration, 'quadInOut')
				noteTweenY('bfSwapY'..i, i+4, defaultDadY[i], duration, 'quadInOut')
			end

		elseif value1 == 'off' then
			for i = 0,3 do
				noteTweenX('dadBackX'..i, i, defaultDadX[i], duration, 'quadInOut')
				noteTweenY('dadBackY'..i, i, defaultDadY[i], duration, 'quadInOut')

				noteTweenX('bfBackX'..i, i+4, defaultBFx[i], duration, 'quadInOut')
				noteTweenY('bfBackY'..i, i+4, defaultBFy[i], duration, 'quadInOut')
			end
		end

	end
end