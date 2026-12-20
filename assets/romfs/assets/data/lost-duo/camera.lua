cam = true
camAngle = true
mult = 0.001 -- NO CAMBIAR
notes = {'GF Sing','note1','note2'}
target = false -- TAMPOCO SE DEBE CAMBIAR
offset = 0
ag = 0
eas = 'QuadOut'

midBfOffX, midBfOffY, midDadOffX, midDadOffY = 0, 0, 0, 0
secs = 0.001

local function num(v, def)
	local n = tonumber(v)
	return n ~= nil and n or def
end

local function updateSecs()
	secs = mult * num(getProperty('cameraSpeed'), 1) * num(getPropertyFromClass('flixel.FlxG', 'sound.music.pitch'), 1)
end

local function updateMids()
	local bfX, bfY = getMidpointX('boyfriend'), getMidpointY('boyfriend')
	local dadX, dadY = getMidpointX('dad'), getMidpointY('dad')
	midBfOffX = bfX + ((num(getProperty('boyfriendCameraOffset[0]'), 0) - 100) - num(getProperty('boyfriend.cameraPosition[0]'), 0))
	midBfOffY = bfY + (num(getProperty('boyfriendCameraOffset[1]'), 0) + num(getProperty('boyfriend.cameraPosition[1]'), 0))
	midDadOffX = dadX + ((num(getProperty('opponentCameraOffset[0]'), 0) + 150) + num(getProperty('dad.cameraPosition[0]'), 0))
	midDadOffY = bfY + (num(getProperty('opponentCameraOffset[1]'), 0) + num(getProperty('dad.cameraPosition[1]'), 0))
end

function goodNoteHit(_,d,t,s)
	follow(d,true,t)
end
function opponentNoteHit(_,d,t,s)
	follow(d,false,t)
end
function noteMiss(_,_,t,s)
	follow(nil,false,t)
end
function reseteo()
	updateSecs()
	setPo(0,0,0)
end
function follow(d,mt,t)
	if cam then for _, n in ipairs(notes) do
			if mustHitSection == mt and t ~= n then
				updateSecs()
				setPo((d == 0 and -offset or d == 3 and offset),(d == 1 and offset or d == 2 and -offset),(d == 0 and -ag or d == 3 and ag))
			end
	end end
end
function onBeatHit()
	if curBeat %8 == 0 then
		reseteo()
	end
end
function onEvent(n,v1)
	if n == 'camera_target' then
		updateMids()
		target = v1
		if v1 == 'gf' then
			triggerEvent('Camera Follow Pos',(midBfOffX<midDadOffX and midBfOffX or midDadOffX) + math.abs(midBfOffX - midDadOffX)/2,(midBfOffY<midDadOffY and midBfOffY or midDadOffY) + math.abs(midBfOffY - midDadOffY)/2 - 175)

		elseif v1 == 'gf2' then
				triggerEvent('Camera Follow Pos',(midBfOffX<midDadOffX and midBfOffX or midDadOffX) + math.abs(midBfOffX - midDadOffX)/2,(midBfOffY<midDadOffY and midBfOffY or midDadOffY) + math.abs(midBfOffY - midDadOffY)/2 - 75)
		elseif v1 == '' then
			triggerEvent('Camera Follow Pos')
		end
	end
end
function setPo(x,y,a)
	doTweenX('camX','camGame.targetOffset',x, secs,eas)
	doTweenY('camY','camGame.targetOffset',y, secs,eas)
	if camAngle then
		doTweenAngle('camGameAngle','camGame',a,secs+0.45,'linear')
	end
end
function onStepHit()
	if curStep == 416 or curStep == 703 or curStep == 767 or curStep == 831 or curStep == 895 then
	offset = 30
	ag = 3
    end
	if curStep == 687 or curStep == 751 or curStep == 815  or curStep == 879 or curStep == 927 then
		offset = 0
		ag = 0
    end
end
