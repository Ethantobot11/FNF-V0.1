function onEvent(n,v1,v2)
	if n == 'camera_target' then
setProperty('cameraSpeed', v2)
end
end