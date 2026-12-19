package;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

/**
 * One place that decides where every asset comes from (same idea as Paths in the original FNF / Psych Engine).
 *
 * Lookup order: enabled mods (top of the Mods list first), then the base game in romfs:/assets/.
 * Keys are relative to the assets folder:  "images/menuBG.t3x"  ->  romfs:/assets/images/menuBG.t3x
 * A mod uses the same layout without the "assets" level:  sdmc:/FNF/mods/<mod>/images/menuBG.t3x
 *
 * Assets must already be in the 3DS formats (.t3x images, .cea animations, .cwav audio), exactly like the base game.
 */
class Paths {
	public static inline var BASE:String = 'romfs:/assets/';

	/** Returns the real path of `key` (mods first, then base game), or null if it exists nowhere. */
	public static function resolve(key:String):Null<String> {
		#if sys
		for (folder in ModManager.activePaths()) {
			final p:String = folder + key;
			if (FileSystem.exists(p)) return p;
		}
		final b:String = BASE + key;
		if (FileSystem.exists(b)) return b;
		#end
		return null;
	}

	/** Like resolve() but never null: falls back to the base game path so callers always get a usable string. */
	public static function getPath(key:String):String {
		final r:Null<String> = resolve(key);
		return r != null ? r : BASE + key;
	}

	public static function exists(key:String):Bool {
		return resolve(key) != null;
	}

	public static function image(key:String):String return getPath('images/' + key + '.t3x');
	public static function cea(key:String):String return getPath('images/' + key + '.cea');
	public static function sound(key:String):String return getPath('sounds/' + key + '.cwav');
	public static function music(key:String):String return getPath('music/' + key + '.cwav');
	public static function font(key:String):String return getPath('fonts/' + key);
	public static function json(key:String):String return getPath(key + '.json');
	public static function lua(key:String):String return getPath(key + '.lua');

	/** "Dad Battle" -> "dad-battle" (same rule as formatToSongPath in Psych). */
	public static function formatSong(song:String):String {
		return song.toLowerCase().replace(' ', '-');
	}

	public static function inst(song:String):String return getPath('songs/' + formatSong(song) + '/Inst.cwav');
	public static function voices(song:String):String return getPath('songs/' + formatSong(song) + '/Voices.cwav');
	public static function hasVoices(song:String):Bool return exists('songs/' + formatSong(song) + '/Voices.cwav');

	/** data/<folder>/<file>.json  (file = "tutorial", "tutorial-hard", "events" ...) */
	public static function chartKey(folder:String, file:String):String {
		return 'data/' + formatSong(folder) + '/' + formatSong(file) + '.json';
	}

	public static function getText(key:String):Null<String> {
		#if sys
		final p:Null<String> = resolve(key);
		if (p != null) return File.getContent(p);
		#end
		return null;
	}

	static function roots():Array<String> {
		final r:Array<String> = ModManager.activePaths().copy();
		r.push(BASE);
		return r;
	}

	/** Names inside a folder, merged from every mod + the base game (each name once). */
	public static function readDirectory(key:String):Array<String> {
		final out:Array<String> = [];
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (FileSystem.exists(d) && FileSystem.isDirectory(d)) {
				for (f in FileSystem.readDirectory(d)) {
					if (out.indexOf(f) == -1) out.push(f);
				}
			}
		}
		#end
		return out;
	}

	/** Full paths of every file with extension `ext` (e.g. ".lua") in a folder; a mod file hides a base file with the same name. */
	public static function listFiles(key:String, ext:String):Array<String> {
		final out:Array<String> = [];
		final seen:Map<String, Bool> = new Map();
		#if sys
		for (root in roots()) {
			final d:String = root + key;
			if (!FileSystem.exists(d) || !FileSystem.isDirectory(d)) continue;
			for (f in FileSystem.readDirectory(d)) {
				if (!f.toLowerCase().endsWith(ext) || seen.exists(f)) continue;
				seen.set(f, true);
				out.push(d + '/' + f);
			}
		}
		#end
		return out;
	}
}
