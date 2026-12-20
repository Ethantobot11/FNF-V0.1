function onCreate()
	-- background
	local bg = 'stage'
	if not checkFileExists('images/' .. bg .. '.t3x') then
		bg = 'stageback' -- fall back to the stage art that ships with the game
	end
	makeLuaSprite('roblox', bg, 0, 0)
	setScrollFactor('roblox', 1, 1)
	setGraphicSize('roblox', 1280, 720)
	updateHitbox('roblox')
	screenCenter('roblox', 'xy')
	addLuaSprite('roblox', false)
	close(true); --For performance reasons, close this script once the stage is fully loaded, as this script won't be used anymore after loading the stage
end
