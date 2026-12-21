package backend;

import citro.object.CitroObject;

/**
 * Code approximations of the .frag shaders that map to the 3DS fixed-function
 * tint modes. Per-pixel/framebuffer shaders (bloom, blur, chroma, NTSC, ...)
 * cannot be reproduced without a real fragment shader.
 */
class ShaderEffects {
	public static function reset(o:CitroObject):Void {
		if (o == null) return;
		o.tintMode = 0;
		o.tintStrength = -1;
		o.color = cast 0xFFFFFFFF;
	}

	/** Greyscale-ish via the luma tint mode. */
	public static function greyscale(o:CitroObject):Void {
		if (o == null) return;
		o.tintMode = 2;
		o.color = cast 0xFFFFFFFF;
		o.tintStrength = 1;
	}

	/** Colour inversion via one-minus-subtract with black. */
	public static function invert(o:CitroObject):Void {
		if (o == null) return;
		o.tintMode = 6;
		o.color = cast 0xFF000000;
		o.tintStrength = 1;
	}

	/** Multiplicative tint. */
	public static function multiply(o:CitroObject, color:Int):Void {
		if (o == null) return;
		o.tintMode = 1;
		o.color = cast color;
		o.tintStrength = 1;
	}

	/** Additive brightness. */
	public static function brighten(o:CitroObject, color:Int):Void {
		if (o == null) return;
		o.tintMode = 3;
		o.color = cast color;
		o.tintStrength = 1;
	}
}
