package backend;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;


class Paths {
	public static inline var BASE:String = 'romfs:/assets/';

	/** Where a 3DSX build can find its assets on the SD card. */
	public static var SD_BASES:Array<String> = [
		'sdmc:/3ds/FNF/romfs/assets/',
		'sdmc:/3ds/FNF/assets/',
		'sdmc:/FNF/assets/'
	];

	/** Extra in-ROM asset roots (week-specific assets, like Psych's week3 folder). */
	public static var EXTRA_BASES:Array<String> = [
		'romfs:/assets/week3/',
		'sdmc:/3ds/FNF/romfs/assets/week3/',
		'sdmc:/3ds/FNF/assets/week3/',
		'sdmc:/FNF/assets/week3/'
	];

	
	public static function resolve(key:String):Null<String> {
		#if sys
		for (folder in ModManager.activePaths()) {
			final p:String = folder + key;
			if (FileSystem.exists(p)) return p;
		}
		final b:String = BASE + key;
		if (FileSystem.exists(b)) return b;
		for (base in EXTRA_BASES) {
			final p:String = base + key;
			if (FileSystem.exists(p)) return p;
		}
		// 3DSX has no embedded RomFS, so fall back to the SD card layout.
		for (base in SD_BASES) {
			final p:String = base + key;
			if (FileSystem.exists(p)) return p;
		}
		#end
		return null;
	}

	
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

	
	public static function formatSong(song:String):String {
		return song.toLowerCase().replace(' ', '-');
	}

	public static function inst(song:String):String return getPath('songs/' + formatSong(song) + '/Inst.cwav');
	public static function voices(song:String):String return getPath('songs/' + formatSong(song) + '/Voices.cwav');
	public static function hasVoices(song:String):Bool return exists('songs/' + formatSong(song) + '/Voices.cwav');

	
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
		for (base in EXTRA_BASES) r.push(base);
		for (base in SD_BASES) r.push(base);
		return r;
	}

	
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
