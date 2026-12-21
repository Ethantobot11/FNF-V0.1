package backend;

import citro.object.CitroObject;

/**
 * Code-only fake glitch: jitter, RGB-ish color banding, flicker and skew.
 * The 3DS renderer has no runtime fragment shader support.
 */
class GlitchEffect {
	public static function apply(obj:CitroObject, songTime:Float):Void {
		if (obj == null) return;
		var t:Float = songTime * 0.02;

		obj.x += Math.sin(t * 17.0) * 2.5 + Math.sin(t * 41.0) * 1.2;
		obj.y += Math.cos(t * 13.0) * 1.8;

		var band:Int = Std.int(t * 6) % 5;
		obj.angle = band == 0 ? Math.sin(t * 9.0) * 4.0 : 0;

		obj.alpha = Math.sin(t * 31.0) > 0.88 ? 0.35 : 1.0;

		var color:Int = 0xFFFFFFFF;
		switch (band) {
			case 0: color = 0xFFFF66FF;
			case 1: color = 0xFF66FFFF;
			case 2: color = 0xFFFFFF66;
			default:
		}
		obj.color = cast color;
	}

	public static function reset(obj:CitroObject):Void {
		if (obj == null) return;
		obj.angle = 0;
		obj.alpha = 1;
		obj.color = cast 0xFFFFFFFF;
	}
}
