package haxe3ds;

#if (!wiiu || !cafe)


@:cppInclude("3ds.h")
class Env {
	
	public static var is3DSX(get, null):Bool;
	static inline function get_is3DSX():Bool {
		return untyped __cpp__('envIsHomebrew()');
	}

	
	public static var isUsing3DS(get, null):Bool;
	static function get_isUsing3DS():Bool {
		var isLuma:Bool = false;
		untyped __cpp__('
			Handle lumaCheck;
			isLuma = R_SUCCEEDED(svcConnectToPort(&lumaCheck, "hb:ldr"));
			if(isLuma) svcCloseHandle(lumaCheck)
		');
		return isLuma;
	}
}

#end