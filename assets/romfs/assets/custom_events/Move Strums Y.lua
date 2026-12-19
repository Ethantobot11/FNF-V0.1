function onEvent(name, value1, value2)
	if name ~= 'Move Strums Y' then return end

	local mode = tonumber(value1) or 0

	local split = stringSplit(value2, ',')
	local amount = tonumber(split[1]) or 0
	local steps = tonumber(split[2]) or 0

	local time = (steps == 0) and 0 or (steps * stepCrochet / 1000)

	if mode == 0 or mode == 1 then
		for i = 0, 3 do
			local y = getPropertyFromGroup('opponentStrums', i, 'y') + amount
			if time <= 0 then
				setPropertyFromGroup('opponentStrums', i, 'y', y)
			else
				noteTweenY('oppMoveY'..i, i, y, time, 'quadOut')
			end
		end
	end

	if mode == 0 or mode == 2 then
		for i = 0, 3 do
			local id = i + 4
			local y = getPropertyFromGroup('playerStrums', i, 'y') + amount
			if time <= 0 then
				setPropertyFromGroup('playerStrums', i, 'y', y)
			else
				noteTweenY('plyMoveY'..i, id, y, time, 'quadOut')
			end
		end
	end
end
