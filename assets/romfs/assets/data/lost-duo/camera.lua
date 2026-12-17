cam = true
camAngle = true
mult = 0.001 -- NO CAMBIAR
notes = {'GF Sing','note1','note2'}
target = false -- TAMPOCO SE DEBE CAMBIAR
offset = 0
ag = 0
eas = 'QuadOut'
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
	setPo(0,0,0)
end
function follow(d,mt,t)
	if cam then for _, n in ipairs(notes) do
			if mustHitSection == mt and t ~= n then
				setPo((d == 0 and -offset or d == 3 and offset),(d == 1 and offset or d == 2 and -offset),(d == 0 and -ag or d == 3 and ag))
			end
	end end
end
function onUpdate()
	secs = mult *  getProperty('cameraSpeed') * getPropertyFromClass('flixel.FlxG', 'sound.music.pitch')
	if target == 'bf' then
		cameraSetTarget('boyfriend')
	elseif target == 'dad' then
		cameraSetTarget('dad')
	end
	midBfOffX = getMidpointX('boyfriend')+((getProperty('boyfriendCameraOffset[0]')-100)-getProperty('boyfriend.cameraPosition[0]'))
	midBfOffY = getMidpointY('boyfriend')+(getProperty('boyfriendCameraOffset[1]')+getProperty('boyfriend.cameraPosition[1]'))
	midDadOffX = getMidpointX('dad')+((getProperty('opponentCameraOffset[0]')+150)+getProperty('dad.cameraPosition[0]'))
	midDadOffY = getMidpointY('boyfriend')+(getProperty('opponentCameraOffset[1]')+getProperty('dad.cameraPosition[1]'))
end
function onBeatHit()
	if curBeat %8 == 0 then
		reseteo()
	end
end
function onEvent(n,v1)
	if n == 'camera_target' then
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