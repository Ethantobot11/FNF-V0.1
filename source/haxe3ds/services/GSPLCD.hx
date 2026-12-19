package haxe3ds.services;

import haxe3ds.types.Result;
import cpp.UInt8;
import cpp.UInt32;

enum abstract GSPLCDScreen(Int) {
	
	var TOP = 1;

	
	var BOTTOM;

	
	var BOTH;
}


@:cppInclude("haxe3ds_Utils.h")
class GSPLCD {
	
	public static var LED(null, set):Bool;
	static function set_LED(LED):Bool {
		untyped __cpp__('GSPLCD_SetLedForceOff(!LED)');
		return LED;
	}

	
	public static var vendors(get, null):UInt8;
	static function get_vendors():UInt8 {
		return untyped __cpp__('API_GETTER(u8, GSPLCD_GetVendors, 0)');
	}

	
	public static inline function init() {
		untyped __cpp__('gspLcdInit()');
	}

	
	public static function setBacklight(screen:GSPLCDScreen, enable:Bool):Result {
		return untyped __cpp__('enable ? GSPLCD_PowerOnBacklight(screen) : GSPLCD_PowerOffBacklight(screen)');
	}

	
	public static function getScreenBrightness(screen:GSPLCDScreen):UInt8 {
		var r:UInt32 = 0;
		untyped __cpp__('GSPLCD_GetBrightness(screen, &r)');
		return r;
	}

	
	public static function setScreenBrightness(screen:GSPLCDScreen, brightness:UInt8):Result {
		var res:Result = 0;
		untyped __cpp__('res = GSPLCD_SetBrightnessRaw(screen, (u32)(brightness < 16 ? 16 : brightness > 172 ? 172 : brightness))');
		return res;
	}

	
	public static inline function exit() {
		untyped __cpp__('gspLcdExit()');
	}
}