package;

import citro.CitroG;
import citro.state.CitroState;
import citro.object.CitroSprite;
import citro.object.CitroText;
import citro.object.CitroAnimate;
import citro.backend.CitroSound;
import citro.backend.CitroSoundSystem;
import Controls;
import Song;
import Character;
import JsonUtil;
#if sys
import sys.FileSystem;
#end

class LoadingState extends CitroState {
	static inline var MIN_TIME:Float = 0.6;

	var target:CitroState;
	var funkay:CitroSprite;
	var loadBar:CitroSprite;
	var statusText:CitroText;
	var controls:Controls;

	var tasks:Array<String->Void> = [];
	var taskIndex:Int = 0;
	var progress:Float = 0;
	var elapsedTotal:Float = 0;
	var finished:Bool = false;

	public function new(target:CitroState) {
        super();
		this.target = target;
	}

	override public function create():Void {
		controls = new Controls();
		CitroG.sound.stopMusic();
		CitroG.caches.clear();

		var bg = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFFCAFF4D);
		bg.bottom = false;
		CitroG.state.members.push(bg);

		funkay = new CitroSprite(0, 0);
		try funkay.loadGraphic('romfs:/assets/images/funkay.t3x') catch (e:Dynamic) {}
		funkay.bottom = false;
		funkay.screenCenter();
		CitroG.state.members.push(funkay);

		loadBar = new CitroSprite(0, CitroG.HEIGHT - 18);
		loadBar.makeGraphic(CitroG.WIDTH, 8, 0xFFFF16D2);
		loadBar.bottom = false;
		CitroG.state.members.push(loadBar);

		statusText = new CitroText(0, CitroG.HEIGHT - 40, "Loading...");
		statusText.alignment = CENTER;
		statusText.screenCenter(X);
		statusText.scale.set(0.4, 0.4);
		statusText.bottom = false;
		CitroG.state.members.push(statusText);

		var songName = (PlayState.SONG != null) ? PlayState.SONG.songNameLower : "tutorial";
		var folder = 'romfs:/assets/songs/' + songName + '/';

		tasks.push(function(label) warmSound(folder + "Inst.cwav", "Inst"));
		if (PlayState.SONG != null && PlayState.SONG.needsVoices)
			tasks.push(function(label) warmSound(folder + "Voices.cwav", "Voices"));

		tasks.push(function(label) warmT3X('romfs:/assets/images/stageback.t3x'));
		tasks.push(function(label) warmT3X('romfs:/assets/images/stagefront.t3x'));
		tasks.push(function(label) warmCEA('romfs:/assets/images/NOTE_assets.cea'));
		tasks.push(function(label) warmCEA('romfs:/assets/images/noteSplashes.cea'));

		if (PlayState.SONG != null) {
			var chars = [PlayState.SONG.player1, PlayState.SONG.player2, PlayState.SONG.gfVersion];
			for (c in chars) tasks.push(function(label) warmCharacter(c));
		}

		super.create();
	}

	function warmSound(path:String, label:String):Void {
		if (!FileSystem.exists(path)) { statusText.text = "Missing " + label; return; }
		try { var s = new CitroSound(path); s.load(); } catch (e:Dynamic) { statusText.text = "Audio fail: " + label; }
	}
	function warmT3X(path:String):Void {
		if (!FileSystem.exists(path)) return;
		try { var sp = new CitroSprite(); sp.loadGraphic(path); sp.destroy(); } catch (e:Dynamic) {}
	}
	function warmCEA(path:String):Void {
		if (!FileSystem.exists(path)) return;
		try { var a = new CitroAnimate(path); a.destroy(); } catch (e:Dynamic) {}
	}
	function warmCharacter(name:String):Void {
		try { var c = new Character(-2000, -2000, name); c.destroy(); } catch (e:Dynamic) {}
	}

	override public function update(delta:Int):Void {
		var elapsed:Float = delta / 1000.0;
		elapsedTotal += elapsed;
		if (taskIndex < tasks.length) {
			var label = 'task $taskIndex';
			try tasks[taskIndex](label) catch (e:Dynamic) trace("preload error: " + e);
			taskIndex++;
			progress = taskIndex / tasks.length;
			statusText.text = "Loading... " + Std.int(progress * 100) + "%";
		} else if (elapsedTotal >= MIN_TIME && !finished) {
			finished = true;
			onLoad();
			return;
		}

		loadBar.scale.x += (progress - loadBar.scale.x) * (elapsed * 12.0);
		if (loadBar.scale.x < 0.001) loadBar.scale.x = 0.001;
		if (controls.ACCEPT && taskIndex >= tasks.length) { finished = true; onLoad(); return; }

		super.update(delta);
	}

	function onLoad():Void {
		CitroG.switchStateKeepCache(target);
	}

	public static function loadAndSwitchState(target:CitroState):Void {
		CitroG.switchState(new LoadingState(target));
	}
}