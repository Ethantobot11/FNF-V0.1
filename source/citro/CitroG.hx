package citro;

#if (!wiiu || !cafe)

import citro.backend.CitroCache;
import citro.backend.CitroSoundSystem;
import citro.backend.CitroTimer;
import citro.backend.CitroTween;
import citro.object.CitroCamera;
import citro.math.CitroRandom;
import citro.object.CitroObject;
import citro.state.CitroState;
import citro.state.CitroSubState;
import cpp.Star;
import haxe3ds.applet.WebBrowser;
import haxe3ds.services.FS;
import haxe3ds.services.HID;
import haxe3ds.types.Result;

extern abstract VoidPtr(cpp.Star<Void>) {}


class CitroG {
	
	public static inline var WIDTH:Int = 400;

	
	public static inline var HEIGHT:Int = 240;

	
	public static inline var BOTTOM_WIDTH:Int = 320;

	
	public static var random:CitroRandom = new CitroRandom();

	
	public static var state:CitroState;

	
	public static var substate:CitroSubState;

	
	public static var save:CitroSave = new CitroSave();

	
	public static var deltaTime:Int = 16;

	
	public static var caches:CitroCache = new CitroCache();

	
	public static var targetFps:Int = 60;

	
	public static var globalOverlay:citro.object.CitroObject;
	public static var globalOverlay2:citro.object.CitroObject;

	
    public static var sound:CitroSoundSystem = new CitroSoundSystem();

	
    

	
	public static function overlaps(obj1:CitroObject, obj2:CitroObject):Bool {
		if (obj1 == null || obj2 == null || !obj1.visible || !obj2.visible) {
			return false;
		}

		return obj1.x < obj2.x + (obj2.width * obj2.scale.x) &&
			   obj1.x + (obj1.width * obj1.scale.x) > obj2.x &&
			   obj1.y < obj2.y + (obj2.height * obj2.scale.y) &&
			   obj1.y + (obj1.height * obj1.scale.y) > obj2.y;
	}

	
	public static function isTouching(obj:CitroObject):Bool {
		if (obj == null || !obj.bottom || !obj.visible || !HID.keyHeld(HIDKey.TOUCH)) {
			return false;
		}

		final t:TouchPosition = HID.touch;
		return (obj.x < t.px) &&
			   (obj.x + (obj.width * obj.scale.x) > t.px) &&
			   (obj.y < t.py) &&
			   (obj.y + (obj.height * obj.scale.y) > t.py);
	}

	
	public static function scanObjectsTouched(objects:Array<CitroObject> = null):Array<CitroObject> {
		if (objects == null) {
			objects = substate == null ? state.members : substate.members;
		}

		return objects.filter(object -> return isTouching(object));
	}

	
	public static function openURL(url:String):Result {
		return WebBrowser.launchURL(url);
	}

	
	public static function switchState(State:CitroState) {
		if (State == null) return;

		CitroTimer.reset();
		CitroTween.cta.splice(0, CitroTween.cta.length);

		state.destroy();
		caches.clear();
		(state = State).create();
	}

	public static function switchStateKeepCache(State:CitroState) {
		if (State == null) return;
		CitroTimer.reset();
		CitroTween.cta.splice(0, CitroTween.cta.length);
		if (state != null) state.destroy();
		(state = State).create();
	}

	
	public static function exitGame() {
		if (CitroGame._shouldQuit) {
			return;
		}

		CitroGame._shouldQuit = true;
		if (substate != null) substate.close();
		state.destroy();

		if (save.flush()) {
			#if !IS_3DSX
			FS.flushAndCommit();
			#end
		}
		FS.exit();

		caches.clear();
	}
	#end
}