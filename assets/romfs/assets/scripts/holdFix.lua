function opponentNoteHit(id, noteData, noteType, isSustainNote)
    if isSustainNote then
        setPropertyFromGroup('notes', id, 'noAnimation', true)
    else
        setPropertyFromGroup('notes', id, 'noAnimation', false)
    end
end