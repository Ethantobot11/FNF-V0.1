function onEvent(name, value1, value2)
    if name == 'Flash' then
        local modo = tonumber(value1)
        local steps = tonumber(value2) or 0

        local duration = (steps == 0) and 0 or (steps * stepCrochet / 1000)

        if modo == 1 then
            cameraFlash('camGame', '0xFFFFFFFF', duration, true)

        elseif modo == 2 then
            cameraFlash('camHUD', '0xFFFFFFFF', duration, true)
            cameraFlash('camGame', '0xFFFFFFFF', duration, true)
        end
    end
end
