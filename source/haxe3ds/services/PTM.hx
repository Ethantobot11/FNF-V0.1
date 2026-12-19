package haxe3ds.services;

import cpp.UInt8;
import cpp.UInt16;
import cpp.UInt32;
import haxe3ds.types.Result;


@:cppInclude("haxe3ds_Utils.h")
class PTMU {
	
	public static function init():Result {
		return untyped __cpp__('ptmuInit()');
	}

	
	@:native("ptmuExit")
	public static function exit() {};

	
	public static var shellClosed(get, null):Bool;
	static function get_shellClosed():Bool {
		return untyped __cpp__("API_GETTER(u8, PTMU_GetShellState, 1) == 0");
	}

	
	public static var batteryLevel(get, null):UInt8;
	static function get_batteryLevel():UInt8 {
		return untyped __cpp__("API_GETTER(u8, PTMU_GetBatteryLevel, 5)");
	}

	
	public static var isCharging(get, null):Bool;
	static function get_isCharging():Bool {
		return untyped __cpp__("API_GETTER(u8, PTMU_GetBatteryChargeState, 1)");
	}

	
	public static var isWalking(get, null):Bool;
	static function get_isWalking():Bool {
		return untyped __cpp__("API_GETTER(u8, PTMU_GetPedometerState, 0)");
	}

	
	public static function getStepHistory(hours:UInt32):UInt16 {
		var ret:UInt16 = 0;
		untyped __cpp__("PTMU_GetStepHistory(hours, &ret)");
		return ret;
	}

	
	public static var totalSteps(get, null):UInt32;
	static function get_totalSteps():UInt32 {
		return untyped __cpp__("API_GETTER(u32, PTMU_GetTotalStepCount, 0)");
	}

	
	public static var adapterState(get, null):Bool;
	static function get_adapterState():Bool {
		return untyped __cpp__("API_GETTER(bool, PTMU_GetAdapterState, 0)");
	}
}


@:cppInclude("3ds.h")
class PTMSYSM {
	
	public static function init():Result {
		return untyped __cpp__('ptmSysmInit');
	}

	
	@:native("ptmSysmExit")
	public static function exit() {}

	
	public static function requestSleep():Result {
		return untyped __cpp__('PTMSYSM_RequestSleep()');
	}

	
	public static function clearStepHistory():Result {
		return untyped __cpp__('PTMSYSM_ClearStepHistory()');
	};

	
	public static function clearPlayHistory():Result {
		return untyped __cpp__('PTMSYSM_ClearPlayHistory()');
	}

	
	public static function invalidateSystemTime():Result {
		return untyped __cpp__('PTMSYSM_InvalidateSystemTime()');
	}
}