package objects;

import citro.object.CitroObject.CitroVector2D;

class LuaCameraProxy {
	public var x:Float = 0;
	public var y:Float = 0;
	public var zoom:Float = 1;
	public var alpha:Float = 1;
	public var angle:Float = 0;
	public var visible:Bool = true;

	// Fields modcharts expect from a Psych camera.
	public var width:Float = 1280;
	public var height:Float = 720;
	public var initialZoom:Float = 1;
	public var scaleX:Float = 1;
	public var scaleY:Float = 1;
	public var scroll:CitroVector2D;
	public var _flashOffset:CitroVector2D;
	public var flashSprite:Dynamic;
	public var _fxShakeIntensity:Float = 0;
	public var _fxShakeDuration:Float = 0;

	public function new() {
		scroll = new CitroVector2D();
		scroll.set(0, 0);
		_flashOffset = new CitroVector2D();
		_flashOffset.set(0, 0);
		flashSprite = {rotation: 0.0, x: 0.0, y: 0.0};
	}
}
