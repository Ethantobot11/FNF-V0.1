package backend;

import citro.object.CitroText;
import citro.CitroG;
import backend.ClientPrefs;

@:headerInclude("3ds.h")
@:headerInclude("3ds/os.h")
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
            var memoryUsed:Int = untyped __cpp__("osGetMemRegionUsed(MEMREGION_APPLICATION)");
            if (memoryUsed > memoryPeak) memoryPeak = memoryUsed;
            text = "FPS: " + currentFPS + " | RAM: " + formatBytes(memoryUsed);
            color = currentFPS <= 30 ? 0xFFFF0000 : 0xFF000000;
        } else {
            text = "";
        }
        
        return super.update();
    }

    public static function formatBytes(bytes:Int):String
    {
        if (bytes > 1000000) return Std.string(Math.round(bytes / 1000000 * 100) / 100) + " MB";
        else if (bytes > 1000) return Std.string(Math.round(bytes / 1000 * 100) / 100) + " KB";
        else return bytes + " B";
    }
}