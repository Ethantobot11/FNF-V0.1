package citro.backend;

import g2x.G2Sound;

/**
 * Wii U sound wrapper around G2Sound (SDL2_mixer: wav/ogg/mp3).
 */
class CitroSound {
	public var volume(get, set):Float;
	public var looped(get, set):Bool;
	public var isPlaying(get, null):Bool;
	public var path:String;
	public var isPaused(default, null):Bool = false;

	var inner:G2Sound;
	var startMs:Float = 0;
	var pausedMs:Float = 0;
	var pausedAt:Float = 0;

	public function new(path:String) {
		this.path = path;
		inner = new G2Sound(path);
	}

	function get_volume():Float return inner.volume;
	function set_volume(v:Float):Float {
		inner.volume = v;
		return v;
	}

	function get_looped():Bool return inner.looped;
	function set_looped(v:Bool):Bool {
		inner.looped = v;
		return v;
	}

	function get_isPlaying():Bool return inner.isPlaying;

	public function load():Void {
		inner.load();
	}

	public function play(?force:Bool = false):Void {
		if (inner.isPlaying && !force) return;
		inner.looped = inner.looped;
		inner.play(force);
		startMs = now();
		pausedMs = 0;
		isPaused = false;
	}

	public function stop():Void {
		inner.stop();
		isPaused = false;
	}

	public function pause():Void {
		if (!inner.isPlaying || isPaused) return;
		inner.pause();
		isPaused = true;
		pausedAt = now();
	}

	public function resume():Void {
		if (isPaused) {
			inner.resume();
			pausedMs += now() - pausedAt;
			isPaused = false;
		} else {
			play();
		}
	}

	public function getTime():Float {
		if (!inner.isPlaying) return 0;
		final end = isPaused ? pausedAt : now();
		return end - startMs - pausedMs;
	}

	public function isActuallyPlaying():Bool {
		return inner.isPlaying;
	}

	public function update():Void {
		inner.update();
	}

	static inline function now():Float {
		return Date.now().getTime();
	}
}
