function onCreate()
	-- background shit
	makeLuaSprite('roblox', 'stage', -375, 200);
	setScrollFactor('roblox', 1, 1);
	scaleObject('roblox', 2, 2);
	addLuaSprite('roblox',false)
	close(true); --For performance reasons, close this script once the stage is fully loaded, as this script won't be used anymore after loading the stage
end