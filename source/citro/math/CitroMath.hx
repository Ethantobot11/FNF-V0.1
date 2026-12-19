package citro.math;

import citro.object.CitroObject;





class CitroMath {
	
	public static function roundDecimal(Value:Float, Precision:Int):Float {
		var mult:Float = 1;
		for (_ in 0...Precision)
			mult *= 10;

		return Math.fround(Value * mult) / mult;
	}

	
	public static function lerp(a:Float, b:Float, ratio:Float):Float {
		return a + ratio * (b - a);
	}

	
	public static function distanceBetween(SpriteA:CitroObject, SpriteB:CitroObject):Int {
		var dx:Float = SpriteA.x - SpriteB.x;
		var dy:Float = SpriteA.y - SpriteB.y;
		return Std.int(Math.sqrt(dx * dx + dy * dy));
	}

	
	public static function arrayAddition(array:Array<Float>):Float {
		var fl:Float = 0;
		for (num in array) {
			fl += num;
		}
		return fl;
	}

	
	public static function clamp(x:Float, min:Float = 0, max:Float = 1):Float {
		return x > max ? max : x < min ? min : x;
	}
}