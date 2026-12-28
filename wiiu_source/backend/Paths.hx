package backend;

import sys.FileSystem;
import sys.io.File;

using StringTools;

/**
 * Wii U asset paths. Uses the original PNG/XML/OGG/MP3 assets inside the
 * .wuhb/.wup content (fs:/vol/content/assets/) plus the SD card
 * (fs:/vol/external01/FNF/) for mods / 3DSX-style side-loading.
 */
class Paths {
	public static inline var BASE:String = 'fs:/vol/content/assets/';

	public static var SD_BASES:Array<String> = [
		'fs:/vol/external01/FNF/assets/',
		'fs:/vol/external01/wiiu/apps/FNF/assets/'
	];

	public static var EXTRA_BASES:Array<String> = [
		'fs:/vol/content/assets/week3/',
		'fs:/vol/external01/FNF/assets/week3/'
	];

	static var AUDIO_EXTS:Array<String> = ['.ogg', '.mp3', '.wav'];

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

	public static function image(key:String):String return getPath('images/' + key + '.png');
	public static function cea(key:String):String return getPath('images/' + key + '.cea');
	public static function sound(key:String):String return resolveAudio('sounds/' + key, '.mp3');
	public static function music(key:String):String return resolveAudio('music/' + key, '.mp3');
	public static function font(key:String):String return getPath('fonts/' + key);
	public static function json(key:String):String return getPath(key + '.json');
	public static function lua(key:String):String return getPath(key + '.lua');

	static function resolveAudio(keyNoExt:String, fallbackExt:String):String {
		for (ext in AUDIO_EXTS) {
			final r = resolve(keyNoExt + ext);
			if (r != null) return r;
		}
		return BASE + keyNoExt + fallbackExt;
	}

	public static function formatSong(song:String):String {
		return song.toLowerCase().replace(' ', '-');
	}

	public static function inst(song:String):String return resolveAudio('songs/' + formatSong(song) + '/Inst', '.mp3');

	public static function voices(song:String):String {
		return resolveAudio('songs/' + formatSong(song) + '/Voices', '.mp3');
	}

	public static function hasVoices(song:String):Bool {
		for (ext in AUDIO_EXTS) {
			if (resolve('songs/' + formatSong(song) + '/Voices' + ext) != null) return true;
		}
		return false;
	}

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
