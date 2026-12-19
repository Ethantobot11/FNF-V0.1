function onCreate()

	for i = getProperty('unspawnNotes.length')-1, 0, -1 do
		if getPropertyFromGroup('unspawnNotes', i, 'noteType') == 'Bullet Note' then

			-- evita bullet sustain y del oponente
			if getPropertyFromGroup('unspawnNotes', i, 'isSustainNote') or not getPropertyFromGroup('unspawnNotes', i, 'mustPress') then
				removeFromGroup('unspawnNotes', i)
			else
				-- cambia solo la textura
				setPropertyFromGroup('unspawnNotes', i, 'texture', 'BulletNotes')

				-- evita animaciones normales
				setPropertyFromGroup('unspawnNotes', i, 'noAnimation', true)
				setPropertyFromGroup('unspawnNotes', i, 'noMissAnimation', true)
			end

		end
	end

	precacheImage('BulletNotes')

end