package haxe3ds;

#if (!wiiu || !cafe)

import cpp.UInt64;
import cpp.UInt8;
using StringTools;


enum OSBootEnv {
	PRODUCTION;

	
	DEVELOPER;
	DEBUGGER;
	FIRMWARE;
	UNKNOWN;
}


enum OSRunningHW {
	
	INVALID;

	
	PRODUCT;

	
	TS_BOARD;

	
	KMC_DEBUGGER;

	
	KMC_CAPTURE;

	
	IS_DEBUGGER;

	
	SNAKE_PRODUCT;

	
	SNAKE_IS_DEBUGGER;

	
	SNAKE_IS_CAPTURE;

	
	SNAKE_KMC_DEBUGGER;
}


enum OSNetwork {
	
	INTERNET;

	
	LOCAL;

	
	DISABLED;

	
	ENABLED;
}


typedef OSConfig = {
	
	var bootEnvironment:OSBootEnv;

	
	var runningHardware:OSRunningHW;

	
	var networkState:OSNetwork;
}


@:cppInclude("3ds.h")
class OS {
	
	public static var time(get, null):UInt64;
	static function get_time():UInt64 {
		return untyped __cpp__('osGetTime()');
	}

	
	public static var wifiStrength(get, null):UInt8;
	static function get_wifiStrength():UInt8 {
		return untyped __cpp__('osGetWifiStrength()');
	}

	
	public static var sliderState3D(get, null):Float;
	static function get_sliderState3D():Float {
		return untyped __cpp__('osGet3DSliderState()');
	}

	
	public static var isHeadsetConnected(get, null):Bool;
	static function get_isHeadsetConnected():Bool {
		return untyped __cpp__('osIsHeadsetConnected()');
	}

	
	public static var speedup(null, set):Bool;
	static function set_speedup(speedup:Bool):Bool {
		untyped __cpp__('osSetSpeedupEnable(speedup)');
		return speedup;
	}

	
	public static var version(get, null):String;
	static function get_version():String {
		var out = "";

		untyped __cpp__('
			char in[15];
			osGetSystemVersionDataString(NULL, NULL, in, 15);
			out = in
		');

		return out;
	}

	
	public static function versionToInt(version:String):Int {
		inline function replWholeLetters(str:String, from:String, to:String):String {
			for (lol in from.split("")) str = str.replace(lol, to);
			return str;
		}

		inline function isNumber(i:String):Bool {
			return Std.parseInt(i) != null;
		}

		final l:Int = version.length;
		if (7 < l && l < 12) {
			for (k => i in version.split("")) {
				if (!(isNumber(i) || i == "." || i == "-") != (k+1 == l && !isNumber(i))) {
					return k;
				}
			}

			return Std.parseInt(replWholeLetters(version.substr(0, version.length-1), '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}~', ""));
		}

		return -1;
	}

	
	public static var kernelConfig(get, null):OSConfig;
	static function get_kernelConfig() {
		return {
			bootEnvironment: switch (untyped __cpp__('OS_KernelConfig->env_info')) {
				case 0: PRODUCTION;
				case 1: DEVELOPER;
				case 2: DEBUGGER;
				case 3: FIRMWARE;
				default: UNKNOWN;
			},

			runningHardware: switch(untyped __cpp__('OS_SharedConfig->running_hw')) {
				case 0: INVALID;
				case 1: PRODUCT;
				case 2: TS_BOARD;
				case 3: KMC_DEBUGGER;
				case 4: KMC_CAPTURE;
				case 5: IS_DEBUGGER;
				case 6: SNAKE_PRODUCT;
				case 7: SNAKE_IS_DEBUGGER;
				case 8: SNAKE_IS_CAPTURE;
				case 9: SNAKE_KMC_DEBUGGER;
				default: INVALID;
			},

			networkState: switch(untyped __cpp__('OS_SharedConfig->network_state')) {
				case 2: INTERNET;
				case 3 | 4 | 6: LOCAL;
				case 7: DISABLED;
				default: ENABLED;
			}
		};
	}
}

#end