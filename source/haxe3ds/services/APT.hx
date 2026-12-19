package haxe3ds.services;

#if (!wiiu || !cafe)

import haxe3ds.types.Event;
import haxe3ds.types.Result;

import cpp.UInt8;
import cpp.UInt32;
import cpp.UInt64;


enum abstract APTSystemSettingsFlag(UInt8) {
	
	var NORMAL;

	
	var SETUP;

	
	var INTERNET_SETTINGS_OTHER_SETTINGS = 0x11;

	
	var INTERNET_SETTINGS = 0x6E;

	
	var PARENTAL_CONTROLS;

	
	var PARENTAL_CONTROLS_BIRTHDAY_ENTRY;

	
	var DATA_MANAGEMENT;

	
	var SOFTWARE_MANAGEMENT_SOFTWARES;

	
	var SOFTWARE_MANAGEMENT_EXTRA_DATA;

	
	var NINTENDO_DSI_SOFTWARES;

	
	var STREETPASS_DATA_MANAGEMENT;

	
	var OTHER_SETTINGS_PAGE_4 = 0x77;

	
	var OTHER_SETTINGS_TOUCH_CALIBRATION;

	
	var OTHER_SETTINGS_CIRCLE_PAD;

	
	var OTHER_SETTINGS_SYSTEM_UPDATE;
	
	
	var OTHER_SETTINGS_FORMAT_SYSTEM = 124;
}


enum abstract APTHookType(Int) {
	
	var SUSPEND;

	
	var RESUME;

	
	var SLEEP;

	
	var WAKEUP;

	
	var EXIT;
}


@:cppFileCode('
#include <string.h>
#include "haxe3ds_Utils.h"

aptHookCookie cookie;
void aptHookFunction(APT_HookType _hook, void* param) {
	auto hook = haxe3ds::services::APT_obj::hookHandler;
	if (hook != null()) {
		hook->callEvents(_hook);
	}
}')
class APT {
	
	public static var isNew3DS(get, null):Bool;
	static function get_isNew3DS():Bool {
		return untyped __cpp__('API_GETTER(bool, APT_CheckNew3DS, false)');
	}

	
	public static var programID(get, null):UInt64;
	static function get_programID():UInt64 {
		return untyped __cpp__('API_GETTER(u64, APT_GetProgramID, 0)');
	}

	
	public static var hookHandler = new Event<APTHookType>(() -> untyped __cpp__('aptHook(&cookie, aptHookFunction, nullptr)'));

	
	public static var cpuTimeLimit(get, set):UInt32;
	static function get_cpuTimeLimit():UInt32 {
		var out:UInt32 = 0;
		untyped __cpp__('APT_GetAppCpuTimeLimit(&out)');
		return out;
	}
	static function set_cpuTimeLimit(cpuTimeLimit):UInt32 {
		return untyped __cpp__('APT_SetAppCpuTimeLimit(cpuTimeLimit)');
	}

	
	public static var homeMenu(get, set):Bool;
	static function get_homeMenu():Bool {
		return untyped __cpp__('aptIsHomeAllowed()');
	}
	static function set_homeMenu(homeMenu):Bool {
		untyped __cpp__('aptSetHomeAllowed(homeMenu)');
		return homeMenu;
	}

	
	public static inline function jumpToHomeMenu() {
		untyped __cpp__('aptJumpToHomeMenu()');
	}

	
	public static inline function isHomePressed():Bool {
		return untyped __cpp__('aptCheckHomePressRejected()');
	}

	
	public static function mainLoop():Bool {
		HID.scanInput();

		return 
		#if CITROENGINE 
		untyped __cpp__("aptMainLoop()");
		#else
		untyped __cpp__("gspWaitForVBlank(), gfxSwapBuffers(), aptMainLoop()");
		#end
	}

	
	public static function isActive():Bool {
		return untyped __cpp__('aptIsActive()');
	}

	
	public static var canSleep(get, set):Bool;
	static function get_canSleep():Bool {
		return untyped __cpp__('aptIsSleepAllowed()');
	}
	static function set_canSleep(canSleep):Bool {
		untyped __cpp__('aptSetSleepAllowed(canSleep)');
		return canSleep;
	}

	
	public static inline function shouldJumpToHome():Bool {
		return untyped __cpp__('aptShouldJumpToHome()');
	}

	
	public static function jumpToSystemSettingsWithFlag(flag:APTSystemSettingsFlag = NORMAL):Result {
		final lowTID:UInt32 = switch (CFG.region) {
			case "JPN": 0x00020000;
			case "USA" | "AUS": 0x00021000;
			case "EUR": 0x00022000;
			case "CHN": 0x00026000;
			case "KOR": 0x00027000;
			case "TWN": 0x00028000;
			default: 0x00021000;
		};

		var ret:Result = 0;
		untyped __cpp__('
			u8 paramBuffer[0x300] = { 0};
			u8 workBuffer[0x20] = { 0};

			u32 sceneParam = (u32)flag;
			memcpy(paramBuffer, &sceneParam, 4U);

			if R_FAILED(ret = APT_PrepareToDoApplicationJump(0, 0x00040010ULL << 32 | {0}, MEDIATYPE_NAND)) goto fail;
			if R_FAILED(ret = APT_DoApplicationJump(paramBuffer, 4, workBuffer)) goto fail;

			fail:
		', lowTID);
		return ret;
	}
	#end
}