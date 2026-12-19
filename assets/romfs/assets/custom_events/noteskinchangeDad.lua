dadNoteSkin = ''
dadSplashSkin = ''

function onEvent(name, value1, value2)
	if name == 'noteskinchangeDad' then

		if value1 ~= '' then
			dadNoteSkin = value1

			for i = 0, getProperty('opponentStrums.length')-1 do
				setPropertyFromGroup('opponentStrums', i, 'texture', dadNoteSkin)
			end
		end

		if value2 ~= '' then
			dadSplashSkin = value2
		end

	end
end

function onSpawnNote(id, direction, noteType, isSustainNote)
	if not getPropertyFromGroup('notes', id, 'mustPress') then

		if dadNoteSkin ~= '' then
			setPropertyFromGroup('notes', id, 'texture', dadNoteSkin)
		end

		if dadSplashSkin ~= '' then
			setPropertyFromGroup('notes', id, 'noteSplashTexture', dadSplashSkin)
		end

	end
end