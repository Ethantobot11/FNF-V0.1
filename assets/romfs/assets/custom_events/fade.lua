function onEvent(n, v1, v2)
  if n == 'fade' then
    if v1 == 'in' then
    makeLuaSprite('fade', '', 0, 0)
	makeGraphic('fade', 1280,  720, '000000')
	setObjectCamera('fade', 'other');
	setProperty('fade.alpha', 0)
	addLuaSprite('fade')
        scaleObject('fade', 420, 69);
        doTweenAlpha('fadein', 'fade', 1, v2, 'linear')
    elseif v1 == 'out' then
        doTweenAlpha('fadein', 'fade', 0, v2, 'linear')
    end
  end
end
