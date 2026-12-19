package;

#if sys
import sys.FileSystem;
import sys.io.File;
#end
import haxe.io.BytesInput;
import haxe.io.Path;

using StringTools;

typedef ModInfo = {
	var name:String;
	/** Always ends with '/'. */
	var path:String;
	var enabled:Bool;
	/** A folder picked from anywhere on the SD card (not copied into sdmc:/FNF/mods/). */
	var external:Bool;
	var description:String;
}

typedef InstallResult = {
	var ok:Bool;
	var name:String;
	var files:Int;
	var error:String;
}

/**
 * Keeps the list of mods (order = priority, top wins), which ones are enabled, and installs zips.
 * The list is saved in sdmc:/FNF/modsList.txt, one mod per line:  name|1|externalPath
 */
class ModManager {
	public static inline var ROOT:String = 'sdmc:/FNF/';
	public static inline var MODS_ROOT:String = 'sdmc:/FNF/mods/';
	public static inline var LIST_FILE:String = 'sdmc:/FNF/modsList.txt';

	static final KNOWN_DIRS:Array<String> = [
		'images', 'data', 'songs', 'weeks', 'characters', 'stages', 'scripts', 'custom_events', 'sounds', 'music', 'fonts', 'shaders', 'videos'
	];

	public static var mods:Array<ModInfo> = [];
	static var active:Array<String> = null;
	static var loaded:Bool = false;

	/** Folders of the enabled mods, highest priority first. Cached until the list changes. */
	public static function activePaths():Array<String> {
		if (!loaded) reload();
		if (active == null) {
			active = [];
			for (m in mods) if (m.enabled) active.push(m.path);
		}
		return active;
	}

	public static function reload():Void {
		loaded = true;
		active = null;
		mods = [];
		#if sys
		final seen:Map<String, Bool> = new Map();
		try {
			if (FileSystem.exists(LIST_FILE)) {
				for (raw in File.getContent(LIST_FILE).split('\n')) {
					final line:String = raw.trim();
					if (line == '') continue;
					final parts:Array<String> = line.split('|');
					final name:String = parts[0];
					final enabled:Bool = parts.length < 2 || parts[1] != '0';
					final ext:Bool = parts.length >= 3 && parts[2] != '';
					final path:String = ext ? fixDir(parts[2]) : MODS_ROOT + name + '/';
					if (seen.exists(name) || !FileSystem.exists(path)) continue;
					seen.set(name, true);
					mods.push(makeInfo(name, path, enabled, ext));
				}
			}
			if (FileSystem.exists(MODS_ROOT)) {
				for (f in FileSystem.readDirectory(MODS_ROOT)) {
					final p:String = MODS_ROOT + f;
					if (!FileSystem.isDirectory(p) || seen.exists(f)) continue;
					seen.set(f, true);
					mods.push(makeInfo(f, p + '/', true, false));
				}
			}
		} catch (e:Dynamic) {
			trace('ModManager.reload failed: ' + e);
		}
		#end
	}

	static function makeInfo(name:String, path:String, enabled:Bool, ext:Bool):ModInfo {
		var desc:String = '';
		#if sys
		final pack:String = path + 'pack.json';
		if (FileSystem.exists(pack)) {
			final data:Dynamic = JsonUtil.loadJson(pack);
			final d:Dynamic = JsonUtil.getFieldTrimmed(data, 'description');
			if (d != null) desc = Std.string(d);
		}
		#end
		return {name: name, path: path, enabled: enabled, external: ext, description: desc};
	}

	public static function save():Void {
		#if sys
		try {
			mkdirs(ROOT);
			final lines:Array<String> = [];
			for (m in mods) lines.push(m.name + '|' + (m.enabled ? '1' : '0') + '|' + (m.external ? m.path : ''));
			File.saveContent(LIST_FILE, lines.join('\n'));
		} catch (e:Dynamic) {
			trace('ModManager.save failed: ' + e);
		}
		#end
		active = null;
	}

	public static function setEnabled(index:Int, value:Bool):Void {
		if (index < 0 || index >= mods.length) return;
		mods[index].enabled = value;
		save();
	}

	/** dir = -1 moves up (higher priority), +1 moves down. Returns the new index. */
	public static function move(index:Int, dir:Int):Int {
		final to:Int = index + dir;
		if (index < 0 || index >= mods.length || to < 0 || to >= mods.length) return index;
		final tmp:ModInfo = mods[index];
		mods[index] = mods[to];
		mods[to] = tmp;
		save();
		return to;
	}

	/** Registers a folder as a mod. Folders already inside sdmc:/FNF/mods/ are just enabled. Returns the mod name. */
	public static function addFolder(path:String):String {
		path = fixDir(path);
		final parts:Array<String> = path.split('/').filter(function(s) return s != '');
		var name:String = sanitize(parts.length > 0 ? parts[parts.length - 1] : 'mod');
		final inside:Bool = path.startsWith(MODS_ROOT) && parts.length > 0 && path == MODS_ROOT + parts[parts.length - 1] + '/';
		if (!loaded) reload();
		for (m in mods) {
			if (m.path == path) {
				m.enabled = true;
				save();
				return m.name;
			}
		}
		var unique:String = name;
		var n:Int = 2;
		while (hasName(unique)) unique = name + '_' + (n++);
		mods.push(makeInfo(unique, path, true, !inside));
		save();
		return unique;
	}

	static function hasName(name:String):Bool {
		for (m in mods) if (m.name == name) return true;
		return false;
	}

	/**
	 * Extracts a .zip into sdmc:/FNF/mods/<name>/ and enables it.
	 * If the zip holds one top folder (MyMod/images/...), that folder becomes the mod name.
	 * If it already looks like a mod root (images/, data/, songs/ ... or pack.json), the zip name is used.
	 * Needs zlib in hxcpp (haxe.zip); the whole zip is read into RAM, so keep mods reasonably small.
	 */
	public static function installZip(zipPath:String):InstallResult {
		#if sys
		try {
			final entries = haxe.zip.Reader.readZip(new BytesInput(File.getBytes(zipPath)));
			final names:Array<String> = [];
			for (e in entries) if (isSafe(e.fileName)) names.push(e.fileName);
			if (names.length == 0) return fail('The zip is empty.');

			final zipBase:String = sanitize(Path.withoutExtension(Path.withoutDirectory(zipPath)));
			var rootFiles:Int = 0;
			var hasKnown:Bool = false;
			final tops:Map<String, Bool> = new Map();
			for (n in names) {
				final slash:Int = n.indexOf('/');
				if (slash == -1) {
					rootFiles++;
					if (n == 'pack.json') hasKnown = true;
				} else {
					final t:String = n.substr(0, slash);
					tops.set(t, true);
					if (KNOWN_DIRS.indexOf(t.toLowerCase()) != -1) hasKnown = true;
				}
			}

			var modName:String = zipBase;
			var strip:String = '';
			if (!hasKnown && rootFiles == 0) {
				final keys:Array<String> = [for (k in tops.keys()) k];
				if (keys.length == 1) {
					modName = sanitize(keys[0]);
					strip = keys[0] + '/';
				}
			}

			final dest:String = MODS_ROOT + modName + '/';
			mkdirs(dest);
			var count:Int = 0;
			for (e in entries) {
				var name:String = e.fileName;
				if (!isSafe(name)) continue;
				if (strip != '') {
					if (!name.startsWith(strip)) continue;
					name = name.substr(strip.length);
				}
				if (name == '') continue;
				if (name.endsWith('/')) {
					mkdirs(dest + name);
					continue;
				}
				final data = haxe.zip.Reader.unzip(e);
				final slash:Int = name.lastIndexOf('/');
				if (slash != -1) mkdirs(dest + name.substr(0, slash + 1));
				File.saveBytes(dest + name, data);
				e.data = null;
				count++;
			}

			reload();
			for (m in mods) if (m.name == modName) m.enabled = true;
			save();
			return {ok: true, name: modName, files: count, error: ''};
		} catch (e:Dynamic) {
			return fail(Std.string(e));
		}
		#else
		return fail('No file system.');
		#end
	}

	static function fail(msg:String):InstallResult {
		return {ok: false, name: '', files: 0, error: msg};
	}

	/** Rejects zip-slip style names. */
	static function isSafe(name:String):Bool {
		if (name == null || name == '') return false;
		if (name.indexOf('..') != -1 || name.indexOf('\\') != -1 || name.indexOf(':') != -1) return false;
		if (name.startsWith('/')) return false;
		return true;
	}

	public static function sanitize(name:String):String {
		final s:String = ~/[^A-Za-z0-9 _.\-]/g.replace(name, '_').trim();
		return s == '' ? 'mod' : s;
	}

	public static function fixDir(path:String):String {
		return path.endsWith('/') ? path : path + '/';
	}

	/** Creates a folder and every missing parent (works for sdmc:/a/b/c/). */
	public static function mkdirs(path:String):Void {
		#if sys
		final parts:Array<String> = path.split('/');
		var cur:String = parts.shift();
		for (p in parts) {
			if (p == '') continue;
			cur += '/' + p;
			if (!FileSystem.exists(cur)) FileSystem.createDirectory(cur);
		}
		#end
	}
}
