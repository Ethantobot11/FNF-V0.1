package haxe3ds;

#if (!wiiu || !cafe)

import cpp.UInt8;
import cpp.UInt16;
import cpp.UInt64;
import haxe3ds.types.NanoTime;
import haxe3ds.types.Result;


enum abstract SVCUserBreakType(Int) {
	
	var PANIC;

	
	var ASSERT;

	
	var USER;
}


enum abstract SVCEmulatorID(UInt8) {
	
	var CITRA = 1;

	
	var AZAHAR;
}


enum abstract SVCEmulatorPlatform(UInt8) {
	
	var UNKNOWN;

	
	var WINDOWS;

	
	var LINUX;

	
	var APPLE;

	
	var ANDROID;
}


typedef SVCEmulatorInfo = {
	
	var emulatorID:SVCEmulatorID;

	
	var hostTick:NanoTime;

	
	var emulationSpeed:UInt16;

	
	var platform:SVCEmulatorPlatform;
}


@:cppInclude("3ds.h")
class SVC {
	
	public static inline function sleep(ns:UInt64) {
		untyped __cpp__('svcSleepThread({0})', ns.toInt());
	}

	
	public static var wifiEnabled(default, set):Bool;
	static function set_wifiEnabled(wifiEnabled:Bool):Bool {
		return untyped __cpp__('svcSetWifiEnabled(wifiEnabled)');
	}

	
	public static inline function breakExecution(type:SVCUserBreakType) {
		untyped __cpp__('svcBreak((UserBreakType)type)');
	}

	
	public static inline function debugString(str:String):Result {
		return untyped __cpp__('svcOutputDebugString(str.c_str(), str.length)');
	}

	
	public static function getProcessNames():Null<Array<String>> {
		var out:Array<String> = [];

		untyped __cpp__('
			u32 processIDs[0x50] = { 0};
			s32 count = 0;
			if (R_FAILED(svcGetProcessList(&count, processIDs, 0x50))) {
				return null();
			}

			for (s32 i = 0; i < count; i++) {
				Handle process;
				if (R_FAILED(svcOpenProcess(&process, processIDs[i]))) {
					continue;
				}

				char procName[8] = { 0};
				if (R_FAILED(svcGetProcessInfo((s64*)procName, process, 0x10000))) {
					svcCloseHandle(process);
					continue;
				}

				out->push(String(procName));
				svcCloseHandle(process);
			}
		');

		return out;
	}

	public static var emulator(get, null):Null<SVCEmulatorInfo>;
	static function get_emulator():Null<SVCEmulatorInfo> {
		untyped __cpp__('
			#define SVC_PROPERTY(index) \\
				([&]{ \\
					s64 OUT; \\
					svcGetSystemInfo(&OUT, 0x20000, (s32)index); \\
					return OUT; \\
				})()

			s8 eID = SVC_PROPERTY(0);
			if (eID == 0) {
				return null();
			}
		');

		return {
			emulatorID: untyped __cpp__('eID'),
			hostTick: untyped __cpp__('SVC_PROPERTY(1)'),
			emulationSpeed: untyped __cpp__('SVC_PROPERTY(2)'),
			platform: untyped __cpp__('SVC_PROPERTY(12)')
		}
	}
}

#end