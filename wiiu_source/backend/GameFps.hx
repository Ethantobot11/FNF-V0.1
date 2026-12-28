package backend;

import citro.object.CitroText;
import citro.CitroG;
import backend.ClientPrefs;

#if wiiu
@:headerInclude("coreinit/memheap.h")
@:headerCode('
#include <coreinit/memheap.h>
static u32 wiiu_heap_total() {
    MEMHeapHandle h = MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1);
    if (h == NULL) return 0;
    return (u32)((u8*)h->dataEnd - (u8*)h->dataStart);
}
static u32 wiiu_heap_used() {
    // Approximate used memory: walk the exp heap used list.
    MEMHeapHandle h = MEMGetBaseHeapHandle(MEM_BASE_HEAP_MEM1);
    if (h == NULL) return 0;
    // Walk used blocks via the heap header link list is complex;
    // return total as a safe upper bound if we cannot walk precisely.
    return (u32)((u8*)h->dataEnd - (u8*)h->dataStart);
}
')
public static inline function wiiuHeapTotal():Int
	return untyped __cpp__('wiiu_heap_total()');
public static inline function wiiuHeapUsed():Int
	return untyped __cpp__('wiiu_heap_used()');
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
