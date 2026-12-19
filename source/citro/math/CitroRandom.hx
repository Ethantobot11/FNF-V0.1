package citro.math;

import cpp.UInt32;


class CitroRandom {
	
	public function integer(from:Int = 1, to:Int = 2147483647):Int {
		return from + Std.random(to + 1 - from);
	}

	
	public inline function int(from:Int = 1, to:Int = 2147483647):Int {
		return integer(from, to);
	}

	
	public function floating(from:Float = 1, to:Float = 2147483647):Float {
		return from + (Math.random() * (to - from));
	}

	
	public function boolean(chance:Float = 50):Bool {
		return floating(0, CitroMath.clamp(chance, 0, 100)) < chance;
	}

	
	public function color(from:Int = 0xFF000000, to:Int = 0xFFFFFFFF):UInt32 {
		final fromArr:Array<Int> = [for (i in 0...4) (from >> i * 8) & 0xFF];
		final toArr:Array<Int> = [for (i in 0...4) (to >> i * 8) & 0xFF];
		return integer(fromArr[3], toArr[3]) << 24 |
		       integer(fromArr[2], toArr[2]) << 16 |
		       integer(fromArr[1], toArr[1]) << 8 |
		       integer(fromArr[0], toArr[0]);
	}

	
	public function array<T>(Array:Array<T>):T {
		return Array[integer(0, Array.length - 1)];
	}

	public function new() {}
}