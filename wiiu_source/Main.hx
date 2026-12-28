package;

import citro.CitroGame;
import citro.CitroG;
import backend.ClientPrefs;
import backend.CrashHandler;
import backend.GameFps;
import states.TitleState;
import states.FlashingState;

class Main {
	public static function main():Void {
		CrashHandler.init();

		if (CitroG.save.data == null) {
			CitroG.save.data = {};
		}

		ClientPrefs.init();
		final fpsCounter = new GameFps();
		CitroG.globalOverlay = fpsCounter;
		CitroG.targetFps = ClientPrefs.data.framerate;

		try {
			final seenWarning:Bool = CitroG.save.data != null && Reflect.field(CitroG.save.data, 'seenFlashingWarning') == true;
			CitroGame.start(seenWarning ? new TitleState() : new FlashingState());
		} catch (e:Dynamic) {
			CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
		}
	}
}
