package;

import haxe3ds.services.RomFS;
import citro.CitroGame;
import citro.CitroG;

class Main {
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
        
        try {
            CitroGame.start(new TitleState());
        } catch (e:Dynamic) {
            CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
            Sys.exit(1); 
        }
    }
}