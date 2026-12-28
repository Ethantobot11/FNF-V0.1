package haxe3ds;

class OSTime {
	public var ms:Int;
	public function new(ms:Int) this.ms = ms;
	public function toInt():Int return ms;
}

/**
 * Wii U time shim for citro's timer/tween code (OS.time is in milliseconds).
 */
class OS {
	public static var time(get, null):OSTime;
	static function get_time():OSTime {
		return new OSTime(Std.int(Date.now().getTime() % 2147483647));
	}
}
