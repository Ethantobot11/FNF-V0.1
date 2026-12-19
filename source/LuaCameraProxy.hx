package;

/**
 * Stand-in for Psych's secondary cameras (camHUD / camOther).
 * The 3DS port renders with a single camera, so scripts can read and write these
 * fields without hiding or moving the actual game view.
 */
class LuaCameraProxy {
	public var x:Float = 0;
	public var y:Float = 0;
	public var zoom:Float = 1;
	public var alpha:Float = 1;
	public var angle:Float = 0;
	public var visible:Bool = true;

	public function new() {}
}
