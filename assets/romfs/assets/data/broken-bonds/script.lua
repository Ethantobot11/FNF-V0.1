--I was coding this at 2am, so my bad if its kinda scuffed

local gumballPhase1CamZoom = 0.85;
local gumballPhase1BFCamOffset = {160, -10}
local gumballPhase1DADCamOffset = {-60, -48}

function onCreate()
	precacheVideo("Child's Play/Child's Play Midsong")
	precacheVideo("Child's Play/Child's Play Goodbye")

	setProperty("pauseMenuChar", "cumball-hidden")
end

function onCreatePost()
	runHaxeCode([[
		game.gf.kill();
		game.remove(game.gf);
	]])
	--setProperty("iconPibby.visible",false)
	setProperty("blackie.alpha", 1)
	--setHealth(2)

	setObjectCamera("cinematicup", "other")
	setObjectCamera("cinematicdown", "other")
	setProperty("cinematicup.y", -250)
	setProperty("cinematicdown.y", screenHeight + 20)

	makeLuaText("corruptionText", "[FOCUS]", screenWidth, 0, 0)
	setTextFont("corruptionText", "menuTHEME.ttf")
	setTextBorder("corruptionText", 0, "000000")
	setScrollFactor("corruptionText")
	addLuaText("corruptionText")
	setProperty("corruptionText.color", getFlxColor("RED"))
	setObjectCamera("corruptionText", "other")
	setTextSize("corruptionText", 82)
	screenCenter("corruptionText")
	setProperty("corruptionText.alpha", 0)

	setProperty("timeBar.visible", false)
	setProperty("timeTxt.visible", false)
	setProperty("scoreTxt.visible", false)

	makeLuaText("wakeUpTxt", "WAKE UP", screenWidth, 0, 0)
	setTextSize("wakeUpTxt", 128)
	screenCenter("wakeUpTxt")
	setTextAlignment("wakeUpTxt", "center")
	setTextFont("wakeUpTxt", "gumball.ttf")
	setTextBorder("wakeUpTxt", 1, "000000")
	setProperty("wakeUpTxt.color", getFlxColor("RED"))
	addLuaText("wakeUpTxt")
	setObjectCamera("wakeUpTxt", "other")
	setProperty("wakeUpTxt.alpha", 0)
end

local greyscaleObjs = {"background", "wall", "tobiasHappy", "carreyHappy", "pennyNjuke", "idahoHappy", "masami", "alan"}
function doGlitch(text)
	if incompatibleShaders then
		for i = 1, #greyscaleObjs do
			runHaxeCode([[game.getLuaObject("]]..greyscaleObjs[i]..[[").shader = getVar("greyscale");]])
		end
		runHaxeCode([[game.boyfriend.shader = getVar("greyscale");]])
	end
	triggerEvent("Change Character", "dad", "ArtjomC-Opp")
	runHaxeCode([[game.dad.shader = getVar("distortCAWMFNF");]])
	setStrumShaders()
	setProperty("corruptionText.text", text)
	setProperty("corruptionText.alpha", 0.5)
	doTweenAlpha("corruptionText", "corruptionText", 1, 1 / playbackRate, "sineInOut")
	setProperty("corruptionText.visible", true)
end
function removeGlitch()
	setProperty("isCameraOnForcedPos", false)
	for i = 1, #greyscaleObjs do
		removeSpriteShader(greyscaleObjs[i])
	end
	removeSpriteShader("boyfriend")
	removeSpriteShader("dad")
	triggerEvent("Change Character", "dad", "Artjom-Opp")
	removeSpriteShader("dad")
	for i = 0, 3 do removeSpriteShader("opponentStrums.members["..i.."]") end
	cancelTween("corruptionText")
	setProperty("corruptionText.alpha", 0)
end
function onBeatHit()
	scaleObject("iconP2", 1, 1, true)
	scaleObject("iconP1", 1, 1, true)

	setProperty("corruptionText.visible", not getProperty("corruptionText.visible"))
end

local fakeSongNames = {"The Rapper", "The Joy", "The Rewind", "A New Start", "The Darkness", "Your Mom"}
local curFakeName = 1;
function onTimerCompleted(tag, loops, loopsLeft)
	if tag == "textChange" then
		screenCenter("songTitle")
		screenCenter("creditsBar")
		setProperty("songInfo.y", getProperty("songTitle.y") + 105)
		setProperty("songCredits.y", getProperty("songInfo.y") + 35)
	
		curFakeName = curFakeName + 1;
		if curFakeName > #fakeSongNames then curFakeName = 1; end
		setProperty("songTitle.text", fakeSongNames[curFakeName])
	end
	if tag == "isCameraOnForcedPosCooldown" then
		setProperty("isCameraOnForcedPos", false)
	end
end

local finishedVideo = not getVar("videos");
local startedVideo = false;
function onStartCountdown()
	if not finishedVideo and not getDataFromSave("Junior's Pibby Apocalypse Fanbuild", "seenChildsPlayCutscene", false) then
		if not startedVideo then
			startedVideo = true;
			startVideo("Child's Play Intro")
			setDataFromSave("Junior's Pibby Apocalypse Fanbuild", "seenChildsPlayCutscene", true)
			finishedVideo = true;
		end
		return Function_Stop;
	else
		return Function_Continue;
	end
end
local oldSongTime = 0;
function onSongStart()
	--forceCamZoom(0.4)
	oldSongTime = getProperty("songLength")
	setProperty("songLength", 108000)
end


function onTweenCompleted(tag)
	if tag == "camFollowYTweenSlow" then setProperty("isCameraOnForcedPos", false) end
end

function lockOnTarget(dad, zoom)
	setProperty("isCameraOnForcedPos", false)
	if zoom then 
		setProperty("defaultCamZoom", 1.1)
		setProperty("camGame.zoom", 1.1)
 	end
end
function lockOnGumball()
	setProperty("isCameraOnForcedPos", false)
	setProperty("defaultCamZoom", 1.1)
	setProperty("camGame.zoom", 1.1)
end
function flashwhite()
	setProperty("whitey.alpha", 0.4)
	doTweenAlpha("whitey", "whitey", 0, 0.8 / playbackRate, "sineInOut")
end
function flashwhiteShort()
	setProperty("whitey.alpha", 0.4)
	doTweenAlpha("whitey", "whitey", 0, 0.4 / playbackRate, "sineInOut")
end

local creditShits = {"songTitle", "creditsBar", "songInfo", "songCredits"}

function onStepHit()
	if curStep == 10 then
		setProperty("camZooming", false)
		for i = 0, 3 do removeSpriteShader("opponentStrums.members["..i.."]") end

		triggerEvent("Set Blur Amount", "0.3", "")
		if shadersEnabled and incompatibleShaders then setCameraShaders("game", {"greyscale", "bloomFNF", "pibbyFNF", "chromFNF"}) end

		doTweenAlpha("blackieFadeOut", "blackie", 0, 9 / playbackRate)
		setProperty("isCameraOnForcedPos", false)
		doTweenY("camFollow", "camFollow", 500, 10 / playbackRate, "sineInOut")
		setProperty("defaultCamZoom", 2)
		setProperty("camGame.zoom", 2)

		doTweenCameraZoom("camOut", 0.65, 10 / playbackRate, "sineInOut", true)
	end

	if curStep == 112 then
		setObjectCamera("cinematicup", "hud")
		setObjectCamera("cinematicdown", "hud")
		--setProperty("camZooming", true)
		if shadersEnabled and incompatibleShaders then setCameraShaders("game", {"bloomFNF", "pibbyFNF", "chromFNF"}) end
		setProperty("camHUD.alpha", 1)
		cameraFlash("other", "FFFFFF", 1.5)
	end

	if curStep == 208 then
		doTweenX("tweenCamX", "camFollow", getMidpointX('boyfriend') + 200 - getProperty('boyfriend.cameraPosition[0]') + getProperty('boyfriendCameraOffset[0]'), 3 / playbackRate, "sineInOut")
		doTweenY("tweenCamY", "camFollow", getMidpointY('boyfriend') - 30 + getProperty('boyfriend.cameraPosition[1]') + getProperty('boyfriendCameraOffset[1]'), 3 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 0.8, 3 / playbackRate, "sineInOut", true)
	end

	if curStep == 225 then
		doTweenX("tweenCamX", "camFollow", getBFcam()[1], 1.3 / playbackRate, "sineInOut")
		doTweenY("tweenCamY", "camFollow", getBFcam()[2], 1.3 / playbackRate, "sineInOut")
		doTweenAlpha("blackieFadeOut", "blackie", 1, 1.6 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 1.1, 1.3 / playbackRate, "sineInOut", true)
	end

	if curStep == 240 then
		doTweenAlpha("iconP1A", "iconP1", 1, 0.7 / playbackRate, "cubeOut")

		cancelTween("blackieFadeOut")
		--cancelTween("camZoom")
		cancelTween("tweenCamX")
		cancelTween("tweenCamY")
		setProperty("camZooming", true)
		setProperty("isCameraOnForcedPos", false)

		--cameraFlash("hud", "FFFFFF", 1)
		flashwhite()
		setProperty("blackie.alpha", 0)
		--setProperty("camGame.zoom", 0.8)
		setProperty("defaultCamZoom", 0.8)
	end

	if curStep == 272 or curStep == 304 or curStep == 336 then
		--setProperty("isCameraOnForcedPos", true)
		setProperty("boyfriendCameraOffset", {getProperty("boyfriendCameraOffset[0]"), getProperty("boyfriendCameraOffset[1]") + 15})
		setProperty("blackie.alpha", 0.6)
		doTweenAlpha("blackie", "blackie", 0, 0.8 / playbackRate, "sineInOut")
		setProperty("defaultCamZoom", getProperty("defaultCamZoom") + 0.1)
	end

	if curStep == 368 then
		flashwhite()
		setProperty("isCameraOnForcedPos", false)

		runHaxeCode([[game.setOnLuas('mustHitSection', false);]])
		setProperty("defaultCamZoom", 0.65)
	end

	if curStep == 400 then
		flashwhite()

		setProperty("defaultCamZoom", getProperty("defaultCamZoom") + 0.1)
	end

	if curStep == 432 then
		doTweenX("camFollowX", "camFollow", getDADcam()[1], 4 / playbackRate, "sineInOut")
		doTweenY("camFollowY", "camFollow", getDADcam()[2] + 10, 4 / playbackRate, "sineInOut")

		doTweenY("cinematicup", "cinematicup", -260, 4 / playbackRate, "sineInOut")
		doTweenY("cinematicdown", "cinematicdown", screenHeight - 100, 4 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 1, 4 / playbackRate, "sineInOut", true)
	end

	if curStep == 470 then
		doTweenX("iconP2x", "iconP2fake", getProperty("iconP2fake.x") + 50, 1.5 / playbackRate, "cubeOut")
		doTweenY("iconP2y", "iconP2fake", getProperty("iconP2fake.y") - 50, 1.5 / playbackRate, "cubeOut")
		doTweenAlpha("iconP2A", "iconP2", 1, 1.5 / playbackRate, "cubeOut")
	end

	if curStep == 487 then
		setProperty("tobias.alpha", 0.01)
		playAnim("tobiasHappy", "transition", true)
		setProperty("tobiasHappy.alpha", 1)

		setProperty("carrey.visible", false)
		setProperty("carreyHappy.visible", true)
		playAnim("carreyHappy", "transition", true)

		playAnim("pennyNjuke", "transition", true)

		setProperty("idaho.alpha", 0.001)
		playAnim("idahoHappy", "transition", true)
		setProperty("idahoHappy.alpha", 1)

		playAnim("masami", "transition")
		playAnim("alan", "transition")
		--get characters ready
	end

	if curStep == 496 then --CHILD'S PLAY
		playAnim("tobiasHappy", "idle-alt", true)
		playAnim("carreyHappy", "idle")
		playAnim("idahoHappy", "idle", true)
		playAnim("pennyNjuke", "idle-bf")
		playAnim("masami", "idle-alt")
		playAnim("alan", "idle-alt")
		--characters happy

		flashwhite()
		doTweenY("cinematicup", "cinematicup", -330, 1.5 / playbackRate, "cubeOut")
		doTweenY("cinematicdown", "cinematicdown", screenHeight -30, 1.5 / playbackRate, "cubeOut")

		setProperty("isCameraOnForcedPos", false)
		setProperty("defaultCamZoom", 0.6)

		setProperty("boyfriendCameraOffset", gumballPhase1BFCamOffset)
		setProperty("opponentCameraOffset", gumballPhase1DADCamOffset)

		callScript("scripts/Base HUD", "startSongCredits", {4})
	end

	if curStep == 528 or curStep == 560 or curStep == 624 or curStep == 656 or curStep == 688 or curStep == 720 or curStep == 752 then
		triggerEvent("Add Camera Zoom", "", "")
		flashwhite()
	end

	if curStep == 560 then
		setProperty("isCameraOnForcedPos", false)
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
	end

	if curStep == 741 then
		lockOnGumball()
		doGlitch("[FOCUS]")
	end

	if curStep == 752 then
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
		removeGlitch()
	end

	if curStep == 788 then
		doTweenX("tweenCamX", "camFollow", 1250, 1.4 / playbackRate, "sineInOut")
		doTweenY("tweenCamY", "camFollow", 700, 1.4 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 0.7, 1.4 / playbackRate, "sineInOut", true)
		setProperty("isCameraOnForcedPos", false)
	end

	if curStep == 810 then
		lockOnGumball()
		doGlitch("[WRONG]")
	end

	if curStep == 816 then
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
		removeGlitch()
	end

	if curStep == 918 then
		lockOnGumball()
		doGlitch("[TRY HARDER]")
	end

	if curStep == 928 then
		removeGlitch()
		lockOnTarget(false, false)
		triggerEvent("Add Camera Zoom", "", "")
		flashwhite()
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
	end

	if curStep == 944 then --camera beat?
		lockOnTarget(true, false)
		cancelTimer("isCameraOnForcedPosCooldown")
		setProperty("isCameraOnForcedPos", false)
		triggerEvent("Add Camera Zoom", "", "")
		flashwhite()
	end

	if curStep == 960 then --camera beat?
		lockOnTarget(false, false)
		triggerEvent("Add Camera Zoom", "", "")
		flashwhite()
	end
	
	if curStep == 1132 then
		setProperty("defaultCamZoom", 1.2)
		setProperty("opponentCameraOffset", {140, 0})
		--doTweenCameraZoom("camZoom", 1.1, 0.2 / playbackRate, "sineInOut", true)
	end

	if curStep == 1136 then
		setProperty("opponentCameraOffset", gumballPhase1DADCamOffset)
		flashwhite()
		triggerEvent("Add Camera Zoom", "", "")
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
	end

	if curStep >= 1200 and curStep <= 1232 and curStep % 2 == 0 then
		triggerEvent("Add Camera Zoom", "", "")
	end

	if curStep == 1222 then
		setProperty("isCameraOnForcedPos", false)
		doTweenX("tweenCamX", "camFollow", getBFcam()[1] + 175, 2 / playbackRate, "sineInOut")
		doTweenY("tweenCamY", "camFollow", getBFcam()[2] + 50, 2 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 1.17, 2 / playbackRate, "sineInOut", true)
	end

	if curStep == 1252 then
		setProperty("isCameraOnForcedPos", false)
		setProperty("defaultCamZoom", gumballPhase1CamZoom)
	end

	if curStep == 1264 then
		setProperty("iconP1.visible", false)
		setProperty("iconP2.visible", false)

		setProperty("decorations.visible", false)
		setProperty("decorations2.visible", false)

		startVideo("Child's Play/Child's Play Midsong", true, false, false, true)
		setProperty("inCutscene", false)

		setProperty("camHUD.alpha", 0)
		setProperty("blackie.alpha", 1)
		--cameraFlash("other", "FFFFFF", 1.5)
	end

	if curStep == 1389 then
		setProperty("camHUD.alpha", 1)
		setProperty("iconP1.visible", true)
		setProperty("iconP2.visible", true)
		setProperty("pibbyHealthbar.alpha", 1)
		setProperty("scoreTxt.visible", true)
		setProperty("scoreTxt.alpha", 1)
		
		for i = 0, 3 do
			noteTweenAlpha("opNote"..i, i, 1, 0.5 / playbackRate, "sineInOut")
			noteTweenAlpha("playerNote"..i, 4 + i, 1, 0.5 / playbackRate, "sineInOut")
		end

		setProperty("cameraSpeed", 2)

		setProperty("boyfriendCameraOffset", {-125, 0})
		setProperty("opponentCameraOffset", {100, 0})

		--lockOnTarget(true, true)
		setProperty("isCameraOnForcedPos", false)
		setProperty("camFollow.x", getDADcam()[1]-225)
		setProperty("camFollow.y", getDADcam()[2]+35)
		runHaxeCode([[FlxG.camera.snapToTarget();]])
		setProperty("defaultCamZoom", 1.1)
		setProperty("camGame.zoom", 1.1)

		setProperty("cinematicup.y", -360 + 60)
		setProperty("cinematicdown.y", screenHeight - 60)
		runHaxeCode([[FlxTween.tween(game, {songLength: 141000}, 7 / game.playbackRate, {ease: FlxEase.sineIn});]])
	end

	if curStep == 1392 then
		setProperty("defaultCamZoom", 1.3)
		setProperty("camGame.zoom", 1.3)
		doTweenX("camFollowX", "camFollow", getDADcam()[1], 6 / playbackRate, "sineInOut")
		doTweenY("camFollowY", "camFollow", getDADcam()[2], 6 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 0.75, 6 / playbackRate, "sineInOut", true)
	end

	if curStep == 1424 then
		setProperty("isCameraOnForcedPos", false)
	end

	if curStep == 1488 or curStep == 1507 then
		setProperty("isCameraOnForcedPos", false)
		if curStep == 1488 then
			doTweenX("camFollowX", "camFollow", getDADcam()[1] - 87.5, 0.7 / playbackRate, "sineInOut")
			doTweenY("camFollowY", "camFollow", getDADcam()[2] + 12.5, 0.7 / playbackRate, "sineInOut")
		else
			doTweenX("camFollowX", "camFollow", getDADcam()[1] - 175, 0.7 / playbackRate, "sineInOut")
			doTweenY("camFollowY", "camFollow", getDADcam()[2] + 25, 0.7 / playbackRate, "sineInOut")
		end
		doTweenCameraZoom("camZoom", getProperty("defaultCamZoom") + 0.15, 0.7 / playbackRate, "sineInOut", true)
	end

	if curStep == 1548 or curStep == 1580 then
		lockOnTarget(true, false)

		cancelTimer("isCameraOnForcedPosCooldown")
		setProperty("camGame.zoom", 1.15)
		setProperty("defaultCamZoom", 1.15)
		--setProperty("camFollow.x", getProperty("camFollow.x")-50)
	end

	if curStep == 1520 or curStep == 1552 or curStep == 1584 then
		setProperty("isCameraOnForcedPos", false)
		cancelTween("camFollowX")
		cancelTween("camFollowY")
		cancelTween("camZoom")
		setProperty("camZooming", true)
		--setProperty("defaultCamZoom", 0.8)

		setProperty("blackie.alpha", 0.25)
		doTweenAlpha("blackie", "blackie", 0, 1.2 / playbackRate, "sineInOut")

		setProperty("dadShadow_2.alpha", 1)
		setProperty("dadShadow_2.x", getProperty("dad.x"))
		setProperty("dadShadow_2.y", getProperty("dad.y"))
		playAnim("dad", "singUP")
		doTweenX("dadShadow_2x", "dadShadow_2", getProperty("boyfriend.x") - 300, 0.6 / playbackRate, "sineOut")
		doTweenAlpha("dadShadow_2a", "dadShadow_2", 0, 0.6 / playbackRate, "sineOut")

		setProperty("defaultCamZoom", 0.95)
		triggerEvent("Add Camera Zoom", "", "")
		setProperty("boyfriendCameraOffset", {40, -20})
		if curStep == 1584 then
			setProperty("boyfriendCameraOffset", {-125, 0})
			setProperty("defaultCamZoom", 0.75)
		end

		setProperty("cameraSpeed", 4.5)
	end
	if curStep == 1521 or curStep == 1553 or curStep == 1585 then setProperty("cameraSpeed", 2) end
	if curStep == 1520 then
		doTweenAlphaDelay("Masami", "masami", 0, 1.5, "", 2)
	end
	if curStep == 1552 then
		doTweenAlpha("Alan", "alan", 0, 1.5, "")
	end
	if curStep == 1584 then
		doTweenAlphaDelay("Tobias", "tobiasHappy", 0, 1.5, "", 1)
		doTweenAlphaDelay("Carrey", "carreyCorrupted", 0, 1.5, "", 2)
		doTweenAlpha("Idaho", "idaho", 0, 1.5, "")
	end
	if curStep == 1628 then
		doTweenAlpha("Penny and Juke", "pennyNjukeCorrupted", 0, 1.75, "")
	end
	if curStep == 1636 then
		setProperty("isCameraOnForcedPos", false)

		setObjectCamera("theBlackness", "hud")
		doTweenAlpha("theBlackness", "theBlackness", 1, 1 / playbackRate, "sineInOut")
		if shadersEnabled then
			setCameraShaders("game", {"distortFNF"})
			setCustomShaderFloat("distortFNF", "negativity", 0.5);
		end
		doTweenY("camGameTweenY", "camGame", 100, 1 / playbackRate, "sineInOut")

		doTweenAlpha("timeBar", "timeBar", 0, 1 / playbackRate, "sineInOut")
		doTweenAlpha("timeTxt", "timeTxt", 0, 1 / playbackRate, "sineInOut")
		--doTweenAlpha("iconP2", "iconP2", 0, 1 / playbackRate, "sineInOut")
		--doTweenAlpha("iconP1", "iconP1", 0, 1 / playbackRate, "sineInOut")
		doTweenAlpha("pibbyHealthbar", "pibbyHealthbar", 0, 1 / playbackRate, "sineInOut")
		doTweenAlpha("scoreTxt", "scoreTxt", 0, 1 / playbackRate, "sineInOut")
		for i = 0, 3 do
			noteTweenAlpha("opNote"..i, i, 0, 1 / playbackRate, "sineInOut")
			noteTweenAlpha("playerNote"..i, 4 + i, 0, 1 / playbackRate, "sineInOut")
		end
	end

	if curStep <= 1636 and curStep >= 1648 then
		triggerEvent("Set Distortion Amount", "14", "")
	end
	if curStep == 1648 then
		if incompatibleShaders and shadersEnabled then
			setCameraShaders("game", {"blurFNF", "pibbyFNF", "chromFNF"})
		else
			setCameraShaders("game", {"pibbyFNF", "chromFNF"})
		end
		setCustomShaderFloat("distortFNF", "negativity", 0);
		setProperty("cinematicup.y", -360)
		setProperty("cinematicdown.y", screenHeight)

		startVideo("Child's Play/Child's Play Goodbye", true, false, false, true)
		cancelTween("theBlackness")
		setProperty("theBlackness.alpha", 0)
		setProperty("blackie.alpha", 1)
		
		--[[if not middlescroll then
			for i = 0, 3 do
				noteTweenX("plyrNote"..i, i+4, getPropertyFromGroup("playerStrums", i, 'x')-320, 3 / playbackRate, "sineInOut")
			end
		end--]]
	end
	if curStep == 1800 then
		for i = 0, 3 do
			noteTweenAlpha("opNote"..i, i, 1, 1 / playbackRate, "sineInOut")
			noteTweenAlpha("playerNote"..i, 4 + i, 1, 1 / playbackRate, "sineInOut")
		end
	end

	if curStep == 1808 then
		setProperty("pauseMenuChar", "gumball")
		runTimer("textChange", 0.025, 100000)
		setProperty("wakeUpTxt.alpha", 1)
		doTweenAlphaDelay("wakeUpTxt", "wakeUpTxt", 0, 1, "sineInOut", 0.6)
		--runHaxeCode([[game.getLuaObject("wakeUpTxt").shader = getVar("blurFNF");]])

		setProperty("cinematicup.y", -360 + 60)
		setProperty("cinematicdown.y", screenHeight - 60)

		setProperty("iconP1.visible", true)
		setProperty("iconP2.visible", true)

		doTweenAlpha("timeBar", "timeBar", 1, 8 / playbackRate, "sineInOut")
		doTweenAlpha("timeTxt", "timeTxt", 1, 8 / playbackRate, "sineInOut")
		runHaxeCode([[FlxTween.tween(game, {songLength: ]]..oldSongTime..[[}, 11 / game.playbackRate, {ease: FlxEase.sineOut});]])
		setProperty("isCameraOnForcedPos", false)
		setProperty("camGame.zoom", 0.8)
		setProperty("defaultCamZoom", 0.8)
		setProperty("theBlackness.alpha", 0)
		setStrumShaders()
		setProperty("camGame.y", 0)
		cameraFlash("game", "FFFFFF", 1)
		triggerEvent("Set Blur Amount", "2", "")
		setProperty("blackie.alpha", 0)

		for i = 1, #creditShits-2 do
			scaleObject(creditShits[i], 0.4, 0.4, true)
			doTweenX(creditShits[i].."scaleX", creditShits[i]..".scale", 1, 12 / playbackRate)
			doTweenY(creditShits[i].."scaleY", creditShits[i]..".scale", 1, 12 / playbackRate)
			doTweenAlpha(creditShits[i].."fadeIn", creditShits[i], 1, 12 / playbackRate)
		end
	end

	if curStep == 1842 then
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 1872 then
		setProperty("defaultCamZoom", 0.8)
	end
	if curStep == 1902 then
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 1920 then
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 1928 then
		setProperty("defaultCamZoom", 1.1)
	end

	if curStep == 1928 or curStep == 1932 or curStep == 1935 then
		setProperty("camGame.visible", false)
	end
	if curStep == 1930 or curStep == 1934 or curStep == 1936 then
		setProperty("camGame.visible", true)
	end
	--[[if curStep == 1852 then
		setProperty("defaultCamZoom", 1.2)
	end--]]

	if curStep == 1936 then
		setProperty("defaultCamZoom", 0.9)

		doTweenAlpha("timeBar", "timeBar", 1, 1 / playbackRate, "sineInOut")
		doTweenAlpha("timeTxt", "timeTxt", 1, 1 / playbackRate, "sineInOut")
		doTweenAlpha("iconP2", "iconP2", 1, 1 / playbackRate, "sineInOut")
		doTweenAlpha("iconP1", "iconP1", 1, 1 / playbackRate, "sineInOut")
		doTweenAlpha("pibbyHealthbar", "pibbyHealthbar", 1, 1 / playbackRate, "sineInOut")
		doTweenAlpha("scoreTxt", "scoreTxt", 1, 1 / playbackRate, "sineInOut")

		setCameraShaders("game", {"pibbyFNF", "chromFNF"})
		triggerEvent("Set Blur Amount", "0", "")
		cameraFlash("other", "FFFFFF", 1.5 / playbackRate)

		cancelTimer("textChange")
		for i = 1, #creditShits-2 do
			cancelTween(creditShits[i].."scaleX")
			cancelTween(creditShits[i].."scaleY")
			cancelTween(creditShits[i].."fadeIn")
			scaleObject(creditShits[i], 1, 1)
			setProperty(creditShits[i]..".alpha", 1)
		end
		setProperty("songTitle.text", "Child's Play")
		setProperty("songInfo.text", "A Symphony of Sorrow")
		scaleObject("songInfo", 0.8, 0.8, true)
		screenCenter("songTitle")
		screenCenter("creditsBar")
		setProperty("songInfo.y", getProperty("songTitle.y") + 105)
		setProperty("songCredits.y", getProperty("songInfo.y") + 35)

		setProperty("songInfo.x", getProperty("songInfo.x") + 120)
		doTweenAlphaDelay("songInfoFadeIn", "songInfo", 1, 1 / playbackRate, "", 1 / playbackRate)

		doTweenAlphaDelay("songTitleFadeOut", "songTitle", 0, 1 / playbackRate, "", 4 / playbackRate)
		doTweenAlphaDelay("creditsBarFadeOut", "creditsBar", 0, 1 / playbackRate, "", 4 / playbackRate)
		doTweenAlphaDelay("songInfoFadeOut", "songInfo", 0, 1 / playbackRate, "", 4 / playbackRate)
	end

	if curStep == 2000 then
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 2016 then
		setProperty("defaultCamZoom", 1.1)
	end
	if curStep == 2032 then
		setProperty("defaultCamZoom", 1.2)
	end
	if curStep == 2064 then
		lockOnTarget(false, false)
		setProperty("defaultCamZoom", 0.8)
	end
	if curStep == 2128 then
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 2160 then
		setProperty("defaultCamZoom", 1.1)
	end
	if curStep == 2202 then --flash purple?
		flashwhiteShort()
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 2320 then
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 2450 then
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 2512 then
		setProperty("boyfriendCameraOffset", {-75, 0})
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 2544 then
		setProperty("boyfriendCameraOffset", {-60, 0})
		doTweenCameraZoom("camZoom", 1.15, 1.8 / playbackRate, "sineInOut", true)
	end
	if curStep == 2568 then
		setProperty("boyfriendCameraOffset", {-125, 0})
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 2640 then
		setProperty("defaultCamZoom", 1.0)
	end
	if curStep == 2672 then
		setProperty("opponentCameraOffset", {125, 0})
		setProperty("defaultCamZoom", 1.1)
	end
	if curStep == 2704 then
		setProperty("opponentCameraOffset", {100, 0})
		setProperty("defaultCamZoom", 0.9)
	end
	if curStep == 2832 then
		setProperty("isCameraOnForcedPos", false)
		doTweenX("camFollowX", "camFollow", getMidpointX('dad') + 150 + getProperty('dad.cameraPosition[0]') - getProperty('opponentCameraOffset[0]'), 3, "sineInOut")
		doTweenY("camFollowYTweenSlow", "camFollow", getMidpointY('dad') - 100 + getProperty('dad.cameraPosition[1]') + getProperty('opponentCameraOffset[1]'), 3, "sineInOut")
		doTweenCameraZoom("camZoom", 1, 4 / playbackRate, "sineInOut", true)
	end
	if curStep == 2880 then
		setProperty("defaultCamZoom", 1.1)
	end
	if curStep == 2896 then
		setProperty("boyfriendCameraOffset", {-50, 0})
		setProperty("defaultCamZoom", 1.2)
	end
	if curStep == 2956 then
		doTweenAlpha("camHUDFADE", "camHUD", 0, 2.5 / playbackRate, "sineInOut")
		doTweenAlpha("blackie", "blackie", 1, 2.5 / playbackRate, "sineInOut")
		doTweenCameraZoom("camZoom", 0.7, 2.5 / playbackRate, "sineInOut", true)
	end
	if curStep == 3024 then
		flashwhiteShort()
		setProperty("camGame.zoom", 1.1)
		setProperty("defaultCamZoom", 0.75)
		setProperty("blackie.alpha", 0)
	end
	if curStep >= 3024 then
		triggerEvent("Set Glitch Amount", ""..getRandomFloat(0.8, 1.2), "")
		triggerEvent("Set Chromatic Amount", "0.2", "")
	end
	if curStep == 3076 then
		doTweenAlpha("blackie", "blackie", 1, 2 / playbackRate, "sineInOut")
	end
end

function opponentNoteHit(index, noteDir, noteType, isSustainNote)
	if curStep >= 1734 and getHealth() > 0.1 and healthDrain then
		setHealth(getHealth() - 0.025)
	end
end