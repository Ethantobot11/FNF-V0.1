package haxe3ds.services;

import cpp.UInt8;
import cpp.UInt32;

class HIDKey {
	@:native("KEY_START")
	public static var START:UInt32;
	
	@:native("KEY_A")
	public static var A:UInt32;

	@:native("KEY_B")
	public static var B:UInt32;

	@:native("KEY_Y")
	public static var Y:UInt32;

	@:native("KEY_X")
	public static var X:UInt32;

	@:native("KEY_SELECT")
	public static var SELECT:UInt32;

	@:native("KEY_DLEFT")
	public static var DLEFT:UInt32;		

	@:native("KEY_DDOWN")
	public static var DDOWN:UInt32;	

	@:native("KEY_DUP")
	public static var DUP:UInt32;

	@:native("KEY_DRIGHT")
	public static var DRIGHT:UInt32;

	@:native("KEY_R")
	public static var R:UInt32;

	@:native("KEY_L")
	public static var L:UInt32;

	
	@:native("KEY_ZL")
	public static var ZL:UInt32;

	
	@:native("KEY_ZR")
	public static var ZR:UInt32;

	
	@:native("KEY_TOUCH")
	public static var TOUCH:UInt32;

	
	@:native("KEY_CSTICK_RIGHT")
	public static var CSTICK_RIGHT:UInt32;

	
	@:native("KEY_CSTICK_LEFT")
	public static var CSTICK_LEFT:UInt32;

	
	@:native("KEY_CSTICK_UP")
	public static var CSTICK_UP:UInt32;

	
	@:native("KEY_CSTICK_DOWN")
	public static var CSTICK_DOWN:UInt32;

	@:native("KEY_CPAD_RIGHT")
	public static var CPAD_RIGHT:UInt32;

	@:native("KEY_CPAD_LEFT")
	public static var CPAD_LEFT:UInt32;

	@:native("KEY_CPAD_UP")
	public static var CPAD_UP:UInt32;

	@:native("KEY_CPAD_DOWN")
	public static var CPAD_DOWN:UInt32;

	
	@:native("KEY_UP")
	public static var UP:UInt32;

	
	@:native("KEY_DOWN")
	public static var DOWN:UInt32;

	
	@:native("KEY_LEFT")
	public static var LEFT:UInt32;

	
	@:native("KEY_RIGHT")
	public static var RIGHT:UInt32;
}

typedef CirclePosition = {
	
	var dx:Int;

	
	var dy:Int;
}

typedef TouchPosition = {
	
	var px:Int;

	
	var py:Int;
}

typedef AccelVector = {
	
	var x:Int;

	
	var y:Int;

	
	var z:Int;
};

typedef AngularRate = {
	
	var x:Int;

	
	var y:Int;

	
	var z:Int;
};


@:headerInclude("3ds.h")
class HID {
	
	public static inline function scanInput() {
		untyped __cpp__("hidScanInput(); irrstScanInput()");
	}

	
	public static inline function keyPressed(key:UInt32):Bool {
		return untyped __cpp__("(hidKeysDown() & ({0}))", key);
	}

	
	public static inline function keyHeld(key:UInt32):Bool {
		return untyped __cpp__("(hidKeysHeld() & ({0}))", key);
	}

	
	public static inline function keyUp(key:UInt32):Bool {
		return untyped __cpp__("(hidKeysUp() & ({0}))", key);
	}

	
	public static inline function waitForKeyPress(key:UInt32, up:Bool = false) {
		var handler = up ? HID.keyUp : HID.keyPressed;
		while (APT.mainLoop()) {
			if (handler(key)) {
				break;
			}
		}
	}

	
	public static var circlePad(get, null):CirclePosition;
	static function get_circlePad():CirclePosition {
		untyped __cpp__("
			circlePosition temp;
			hidCircleRead(&temp)
		");

		return {
			dx: untyped __cpp__('temp.dx'),
			dy: untyped __cpp__('temp.dy')
		};
	}

	
	public static var cStick(get, null):CirclePosition;
	static function get_cStick():CirclePosition {
		untyped __cpp__("
			circlePosition temp;
			irrstCstickRead(&temp)
		");

		return {
			dx: untyped __cpp__('temp.dx'),
			dy: untyped __cpp__('temp.dy')
		};
	}

	
	public static var touch(get, null):TouchPosition;
	static function get_touch():TouchPosition {
		untyped __cpp__("
			touchPosition temp;
			hidTouchRead(&temp)
		");

		return {
			px: untyped __cpp__('temp.px'),
			py: untyped __cpp__('temp.py')
		};
	}

	
	public static var accel(get, null):AccelVector;
	static function get_accel():AccelVector {
		untyped __cpp__("
			accelVector temp;
			hidAccelRead(&temp)
		");

		return {
			x: untyped __cpp__('temp.x'),
			y: untyped __cpp__('temp.y'),
			z: untyped __cpp__('temp.z')
		};
	}

	
	public static var angular(get, null):AngularRate;
	static function get_angular():AngularRate {
		untyped __cpp__("
			angularRate temp;
			hidGyroRead(&temp);
		");

		return {
			x: untyped __cpp__('temp.x'),
			y: untyped __cpp__('temp.y'),
			z: untyped __cpp__('temp.z')
		};
	}

	
	public static var accelerometer(null, set):Bool;
	static function set_accelerometer(accelerometer):Bool {
		untyped __cpp__('accelerometer ? HIDUSER_EnableAccelerometer() : HIDUSER_DisableAccelerometer()');
		return accelerometer;
	}

	
	public static var gyroscope(null, set):Bool;
	static function set_gyroscope(gyroscope):Bool {
		untyped __cpp__('gyroscope ? HIDUSER_EnableGyroscope() : HIDUSER_DisableGyroscope()');
		return gyroscope;
	}

	
	public static var soundVolume(get, null):UInt8;
	static function get_soundVolume():UInt8 {
		var v:UInt8 = 0;
		untyped __cpp__("HIDUSER_GetSoundVolume(&v)");
		return v;
	}
}