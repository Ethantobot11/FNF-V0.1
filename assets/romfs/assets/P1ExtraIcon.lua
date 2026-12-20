local function setIcon3Frame(index)
	if not luaSpriteExists('icon3') then return end
	setProperty('icon3.srcX', index * 150)
	setProperty('icon3.srcY', 0)
	setProperty('icon3.srcWidth', 150)
	setProperty('icon3.srcHeight', 150)
	setProperty('icon3.useSrcRect', true)
end

function onCreate()
	if not hideHud then
	makeAnimatedLuaSprite('icon3', nil, getProperty('iconP1.x'), getProperty('iconP1.y'))
	loadGraphic('icon3', 'icons/icon-'..getProperty('gf.healthIcon'), 150)
	setObjectCamera('icon3', 'hud')
	addLuaSprite('icon3', true)
	setProperty('icon3.flipX', true)
	--setProperty('icon3.antialiasing', false)
	setObjectOrder('icon3', getObjectOrder('iconP1') - 1)
	end
end
function onUpdatePost()
	if not hideHud then
	setProperty('icon3.y', getProperty('iconP1.y') + 50)
	setProperty('icon3.x', getProperty('iconP1.x') - 50)
	setProperty('icon3.scale.x', getProperty('iconP1.scale.x') - 0.15)
	setProperty('icon3.scale.y', getProperty('iconP1.scale.y') - 0.15)
	setObjectOrder('icon3', getObjectOrder('iconP1') - 1)
	setProperty('icon3.angle', getProperty('iconP1.angle'))
	end
	setIcon3Frame(getProperty('health') < 0.4 and 1 or 0)
end
