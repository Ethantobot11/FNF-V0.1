-- Week 3 / Pico stage (Philadelphy). Ported from Psych's PlayState philly case.
-- Coordinates are Psych's 1280x720 values; FunkinLua scales them for the 3DS.

local trainMoving = false
local windowColors = { 'FF31A2FD', 'FF31FD8C', 'FFFB33F5', 'FFFD4531', 'FFFBA633' }
local curLight = 0

function onCreate()
	makeLuaSprite('phillySky', 'philly/sky', -100, 0)
	addLuaSprite('phillySky', false)

	makeLuaSprite('phillyCity', 'philly/city', -10, 0)
	setGraphicSize('phillyCity', getProperty('phillyCity.width') * 0.85)
	updateHitbox('phillyCity')
	addLuaSprite('phillyCity', false)

	makeLuaSprite('phillyWindow', 'philly/window', getProperty('phillyCity.x'), getProperty('phillyCity.y'))
	setGraphicSize('phillyWindow', getProperty('phillyWindow.width') * 0.85)
	updateHitbox('phillyWindow')
	setProperty('phillyWindow.alpha', 0)
	addLuaSprite('phillyWindow', false)

	makeLuaSprite('phillyBehindTrain', 'philly/behindTrain', -40, 50)
	addLuaSprite('phillyBehindTrain', false)

	makeLuaSprite('phillyStreet', 'philly/street', -40, 50)
	addLuaSprite('phillyStreet', false)

	makeLuaSprite('phillyTrain', 'philly/train', 2000, 360)
	addLuaSprite('phillyTrain', true)
end

function onBeatHit()
	if curBeat % 8 == 4 and not trainMoving and getRandomBool(30) then
		trainMoving = true
		playSound('train_passes', 0.7)
		doTweenX('phillyTrainMove', 'phillyTrain', -2000, 8, 'linear')
	end
	if curBeat % 4 == 0 then
		curLight = curLight + 1
		if curLight >= #windowColors then curLight = 0 end
		setProperty('phillyWindow.color', getColorFromHex(windowColors[curLight + 1]))
		setProperty('phillyWindow.alpha', 1)
	end
end

function onTweenCompleted(tag)
	if tag == 'phillyTrainMove' then
		setProperty('phillyTrain.x', 2000)
		trainMoving = false
	end
end
