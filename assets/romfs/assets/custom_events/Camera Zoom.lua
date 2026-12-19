function onEvent(name, value1, value2)
	if name == 'Camera Zoom' then
		local zoom
		local reset = false

		if value1 == nil or value1 == '' then
			zoom = getProperty('defaultCamZoom')
			reset = true
		else
			zoom = tonumber(value1)
		end
		if zoom == nil then return end

		local steps = 0
		local mode = 1

		if value2 ~= nil and value2 ~= '' then
			local data = stringSplit(value2, ',')
			steps = tonumber(data[1]) or 0
			mode = tonumber(data[2]) or 1
		end

		local time = (steps == 0) and 0 or (steps * stepCrochet / 1000)

		if time > 0 and time < 0.01 then
			time = 0.01
		end

		setProperty('camZooming', false)

		if reset then
			if time == 0 then
				setProperty('camGame.zoom', zoom)
			else
				doTweenZoom('camZoomReset', 'camGame', zoom, time, 'linear')
			end
			setProperty('defaultCamZoom', zoom)
			return
		end

		if time == 0 then
			setProperty('camGame.zoom', zoom)

		elseif mode == 1 then
			doTweenZoom('camZoom1', 'camGame', zoom, time, 'linear')

		elseif mode == 2 then
			doTweenZoom('camZoom2', 'camGame', zoom, time, 'sineOut')

		elseif mode == 3 then
			doTweenZoom('camZoom3A', 'camGame', zoom + 0.06, time * 0.4, 'sineOut')
			runTimer('camZoom3Back', time * 0.4)

		elseif mode == 4 then
			doTweenZoom('camZoom4', 'camGame', zoom, time, 'expoOut')

		elseif mode == 5 then
			doTweenZoom('camZoom5', 'camGame', zoom, time, 'cubeOut')
		end

		setProperty('defaultCamZoom', zoom)
	end
end

function onTimerCompleted(tag)
	if tag == 'camZoom3Back' then
		doTweenZoom('camZoom3B', 'camGame', getProperty('defaultCamZoom'), 0.15, 'sineInOut')
	end
end
