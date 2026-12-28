package backend;

import citro.object.CitroText;
import citro.CitroG;
import backend.ClientPrefs;

#if wiiu
@:headerInclude("coreinit/memheap.h")
function wiiuHeapTotal():Int
	return untyped __cpp__('(MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1) != NULL ? (u32)((u8*)MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1)->dataEnd - (u8*)MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1)->dataStart) : 0)');
function wiiuHeapUsed():Int
	return untyped __cpp__('(MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1) != NULL ? (u32)((u8*)MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1)->dataEnd - (u8*)MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1)->dataStart) : 0)');
#end

class GameFps extends CitroText
{
	public static var memoryPeak:Int = 0;
	private var times:Array<Float> = [];
	private var currentTime:Float = 0;
	public var currentFPS:Int = 0;

	public function new()
	{
		super(4, 2, "");
		scale.x = 0.5;
		scale.y = 0.5;
		bottom = false;
		color = 0xFF000000;
	}

	static function formatBytes(bytes:Int):String
	{
		if (bytes >= 1073741824) return Std.string(Std.int(bytes / 1073741824)) + " GiB";
		if (bytes >= 1048576) return Std.string(Std.int(bytes / 1048576)) + " MiB";
		if (bytes >= 1024) return Std.string(Std.int(bytes / 1024)) + " KiB";
		return Std.string(bytes) + " B";
	}

	override public function update():Bool
	{
		var dt = CitroG.deltaTime > 0 ? CitroG.deltaTime : 16;
		currentTime += dt;
		times.push(currentTime);
		while (times.length > 0 && times[0] < currentTime - 1000) {
			times.shift();
		}
		currentFPS = times.length;
		if (currentFPS > ClientPrefs.data.framerate) currentFPS = ClientPrefs.data.framerate;

		if (ClientPrefs.data.showFPS) {
			#if wiiu
			var memUsed:Int = wiiuHeapUsed();
			if (memUsed > memoryPeak) memoryPeak = memUsed;
			text = "FPS: " + currentFPS + " | RAM: " + formatBytes(memUsed) + " / " + formatBytes(wiiuHeapTotal());
			#else
			text = "FPS: " + currentFPS;
			#end
			color = currentFPS <= 30 ? 0xFFFF0000 : 0xFF000000;
		} else {
			text = "";
		}
		return super.update();
	}
}
