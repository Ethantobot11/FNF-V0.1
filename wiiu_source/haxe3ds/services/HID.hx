package haxe3ds.services;

import g2x.G2;
import g2x.G2Input;

typedef CirclePosition = { var dx:Int; var dy:Int; }
typedef TouchPosition = { var px:Int; var py:Int; }
typedef AccelVector = { var x:Int; var y:Int; var z:Int; }
typedef AngularRate = { var x:Int; var y:Int; var z:Int; }

class HIDKey {
	public static inline var START:Int = G2Key.START;
	public static inline var A:Int = G2Key.A;
	public static inline var B:Int = G2Key.B;
	public static inline var Y:Int = G2Key.Y;
	public static inline var X:Int = G2Key.X;
	public static inline var SELECT:Int = G2Key.SELECT;
	public static inline var DLEFT:Int = G2Key.DLEFT;
	public static inline var DDOWN:Int = G2Key.DDOWN;
	public static inline var DUP:Int = G2Key.DUP;
	public static inline var DRIGHT:Int = G2Key.DRIGHT;
	public static inline var R:Int = G2Key.R;
	public static inline var L:Int = G2Key.L;
	public static inline var ZL:Int = G2Key.ZL;
	public static inline var ZR:Int = G2Key.ZR;
	public static inline var TOUCH:Int = G2Key.TOUCH;
	public static inline var CSTICK_RIGHT:Int = G2Key.CSTICK_RIGHT;
	public static inline var CSTICK_LEFT:Int = G2Key.CSTICK_LEFT;
	public static inline var CSTICK_UP:Int = G2Key.CSTICK_UP;
	public static inline var CSTICK_DOWN:Int = G2Key.CSTICK_DOWN;
	public static inline var CPAD_RIGHT:Int = G2Key.CPAD_RIGHT;
	public static inline var CPAD_LEFT:Int = G2Key.CPAD_LEFT;
	public static inline var CPAD_UP:Int = G2Key.CPAD_UP;
	public static inline var CPAD_DOWN:Int = G2Key.CPAD_DOWN;
	public static inline var UP:Int = G2Key.UP;
	public static inline var DOWN:Int = G2Key.DOWN;
	public static inline var LEFT:Int = G2Key.LEFT;
	public static inline var RIGHT:Int = G2Key.RIGHT;
}

/**
 * 3DS HID shim backed by the G2X-WiiU input layer (GamePad/Pro/Wiimote/touch).
 */
class HID {
	static var allKeys:Array<Int> = [
		G2Key.A, G2Key.B, G2Key.X, G2Key.Y, G2Key.L, G2Key.R,
		G2Key.ZL, G2Key.ZR, G2Key.START, G2Key.SELECT,
		G2Key.DLEFT, G2Key.DRIGHT, G2Key.DUP, G2Key.DDOWN,
		G2Key.CPAD_LEFT, G2Key.CPAD_RIGHT, G2Key.CPAD_UP, G2Key.CPAD_DOWN,
		G2Key.CSTICK_LEFT, G2Key.CSTICK_RIGHT, G2Key.CSTICK_UP, G2Key.CSTICK_DOWN,
		G2Key.TOUCH
	];
	static var lastFrame:Int = -1;
	static var prevMask:Int = 0;
	static var upMask:Int = 0;

	static function currentMask():Int {
		var m = 0;
		for (k in allKeys) if (G2Input.keyHeld(k)) m |= k;
		return m;
	}

	static function ensureUp():Void {
		if (lastFrame != G2.frameCount) {
			final cur = currentMask();
			upMask = prevMask & ~cur;
			prevMask = cur;
			lastFrame = G2.frameCount;
		}
	}

	public static inline function scanInput():Void {}

	public static inline function keyPressed(key:Int):Bool {
		return G2Input.keyPressed(key);
	}

	public static inline function keyHeld(key:Int):Bool {
		return G2Input.keyHeld(key);
	}

	public static function keyUp(key:Int):Bool {
		ensureUp();
		return (upMask & key) != 0;
	}

	public static function waitForKeyPress(key:Int, up:Bool = false):Void {
		// not used on Wii U (the game loop owns input)
	}

	public static var circlePad(get, null):CirclePosition;
	static function get_circlePad():CirclePosition {
		return { dx: Std.int(G2Input.leftStickX * 32767), dy: Std.int(G2Input.leftStickY * 32767) };
	}

	public static var cStick(get, null):CirclePosition;
	static function get_cStick():CirclePosition {
		return { dx: Std.int(G2Input.rightStickX * 32767), dy: Std.int(G2Input.rightStickY * 32767) };
	}

	public static var touch(get, null):TouchPosition;
	static function get_touch():TouchPosition {
		return { px: G2Input.touchX, py: G2Input.touchY };
	}

	public static var audioVolume(get, null):Float;
	static function get_audioVolume():Float return 1.0;
}
