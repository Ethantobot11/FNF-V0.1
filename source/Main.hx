package;

import haxe3ds.services.RomFS;
import haxe3ds.Env;
import citro.CitroGame;
import citro.CitroG;
import haxe.io.Bytes;
import haxe.zip.Uncompress;
import sys.io.File;
import sys.FileSystem;

class Main {
    static function u16(b:Bytes, p:Int):Int {
        return b.get(p) | (b.get(p + 1) << 8);
    }

    static function u32(b:Bytes, p:Int):Int {
        return b.get(p) | (b.get(p + 1) << 8) | (b.get(p + 2) << 16) | (b.get(p + 3) << 24);
    }

    static function mkdirs(dir:String):Void {
        if (dir == null || dir.length == 0 || FileSystem.exists(dir)) return;
        mkdirs(dir.substr(0, dir.lastIndexOf('/')));
        FileSystem.createDirectory(dir);
    }

    /** Minimal ZIP reader for the 3DSX asset pack (stored/deflate entries). */
    static function extractZip(zipPath:String, dest:String):Bool {
        try {
            var data:Bytes = File.getBytes(zipPath);
            var pos:Int = 0;
            while (pos + 30 <= data.length && u32(data, pos) == 0x04034b50) {
                var method:Int = u16(data, pos + 8);
                var compSize:Int = u32(data, pos + 18);
                var nameLen:Int = u16(data, pos + 26);
                var extraLen:Int = u16(data, pos + 28);
                var name:String = data.getString(pos + 30, nameLen).replace('\\', '/');
                var dataStart:Int = pos + 30 + nameLen + extraLen;
                if (compSize < 0 || dataStart + compSize > data.length) return false;

                var raw:Bytes = data.sub(dataStart, compSize);
                var out:Bytes = method == 8 ? Uncompress.run(raw) : raw;
                if (name.indexOf('..') == -1) {
                    var target:String = dest + name;
                    if (name.endsWith('/')) {
                        mkdirs(target);
                    } else {
                        mkdirs(target.substr(0, target.lastIndexOf('/')));
                        File.saveBytes(target, out);
                    }
                }
                pos = dataStart + compSize;
            }
            return true;
        } catch (e:Dynamic) {
            trace('ZIP extract failed: ' + e);
            return false;
        }
    }

    public static function main():Void {
        RomFS.init();
        CrashHandler.init();
        
        if (CitroG.save.data == null) {
            CitroG.save.data = {};
        }

        ClientPrefs.init();
        var fpsCounter = new GameFps();
        CitroG.globalOverlay = fpsCounter;
        CitroG.targetFps = ClientPrefs.data.framerate;

        // A 3DSX has no RomFS: offer to install the asset zip on first launch.
        if (Env.is3DSX && Paths.resolve('images/menuBG.t3x') == null) {
            FileBrowserState.pickExtensions = ['.zip'];
            FileBrowserState.onFilePicked = function(path:String) {
                if (extractZip(path, 'sdmc:/3ds/FNF/')) {
                    CitroG.switchState(new TitleState());
                }
            };
            CitroGame.start(new FileBrowserState());
            return;
        }
        
        try {
            var seenWarning:Bool = CitroG.save.data != null && Reflect.field(CitroG.save.data, 'seenFlashingWarning') == true;
            CitroGame.start(seenWarning ? new TitleState() : new FlashingState());
        } catch (e:Dynamic) {
            CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
            Sys.exit(1); 
        }
    }
}
