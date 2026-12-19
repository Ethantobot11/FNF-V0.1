package citro.c2d;


@:cppInclude("citro2d.h")
class CitroProcessor {
	
	public static var bufferUsage(get, null):Float;
	static function get_bufferUsage():Float
		return untyped __cpp__('C3D_GetCmdBufUsage()');

	
	public static var drawTime(get, null):Float;
	static function get_drawTime():Float
		return untyped __cpp__('C3D_GetDrawingTime()');

	
	public static var processingTime(get, null):Float;
	static function get_processingTime():Float
		return untyped __cpp__('C3D_GetProcessingTime()');
}