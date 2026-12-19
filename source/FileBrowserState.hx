package;

import citro.CitroG;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import ModManager.InstallResult;
#if sys
import sys.FileSystem;
#end

using StringTools;

private typedef BrowserEntry = {name:String, isDir:Bool};

/**
 * The 3DS has no file picker, so this is one: browse the SD card, pick a .zip to install as a mod,
 * or pick a folder to use as a mod without copying it.
 */
class FileBrowserState extends MusicBeatState {
	static inline var ROWS:Int = 9;
	static inline var ROOT_DIR:String = 'sdmc:/';
	static var lastDir:String = ROOT_DIR;

	var dir:String = ROOT_DIR;
	var entries:Array<BrowserEntry> = [];
	var cur:Int = 0;
	var top:Int = 0;
	var rows:Array<CitroText> = [];
	var pathText:CitroText;
	var statusLines:Array<CitroText> = [];
	var pending:Void->Void = null;

	function label(x:Float, y:Float, text:String, scale:Float, bottomScreen:Bool):CitroText {
		final t:CitroText = new CitroText(x, y, text);
		t.alignment = LEFT;
		t.scale.set(scale, scale);
		t.bottom = bottomScreen;
		add(t);
		return t;
	}

	override public function create():Void {
		super.create();

		final bg:CitroSprite = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF202030);
		bg.bottom = false;
		add(bg);

		label(10, 6, 'ADD A MOD  (.zip or folder)', 0.45, false);
		pathText = label(10, 26, '', 0.35, false);
		for (i in 0...ROWS) rows.push(label(14, 48 + i * 20, '', 0.4, false));

		label(10, 10, 'UP/DOWN  move      LEFT/RIGHT  page', 0.35, true);
		label(10, 28, 'A  open folder / install the .zip', 0.35, true);
		label(10, 46, 'X  use this folder as a mod (no copy)', 0.35, true);
		label(10, 64, 'B  parent folder      Y  back to Mods', 0.35, true);
		for (i in 0...3) statusLines.push(label(10, 110 + i * 18, '', 0.38, true));

		loadDir(lastDir);
	}

	function setStatus(a:String, b:String = '', c:String = ''):Void {
		statusLines[0].text = a;
		statusLines[1].text = b;
		statusLines[2].text = c;
	}

	static function cmp(a:String, b:String):Int {
		final x:String = a.toLowerCase();
		final y:String = b.toLowerCase();
		return x < y ? -1 : (x > y ? 1 : 0);
	}

	function loadDir(d:String):Void {
		dir = d;
		lastDir = d;
		entries = [];
		#if sys
		if (d != ROOT_DIR) entries.push({name: '..', isDir: true});
		final dirs:Array<String> = [];
		final files:Array<String> = [];
		try {
			for (f in FileSystem.readDirectory(d)) {
				if (FileSystem.isDirectory(d + f)) dirs.push(f);
				else if (f.toLowerCase().endsWith('.zip')) files.push(f);
			}
		} catch (e:Dynamic) {
			setStatus('Cannot read this folder.');
		}
		dirs.sort(cmp);
		files.sort(cmp);
		for (f in dirs) entries.push({name: f, isDir: true});
		for (f in files) entries.push({name: f, isDir: false});
		#end
		cur = 0;
		top = 0;
		refresh();
	}

	function parentOf(d:String):String {
		final t:String = d.substr(0, d.length - 1);
		return t.substr(0, t.lastIndexOf('/') + 1);
	}

	static function clip(s:String, max:Int):String {
		return s.length > max ? s.substr(0, max - 2) + '..' : s;
	}

	function refresh():Void {
		pathText.text = dir.length > 46 ? '...' + dir.substr(dir.length - 43) : dir;
		if (cur < top) top = cur;
		if (cur >= top + ROWS) top = cur - ROWS + 1;
		for (i in 0...ROWS) {
			final idx:Int = top + i;
			final t:CitroText = rows[i];
			if (idx < entries.length) {
				final e:BrowserEntry = entries[idx];
				t.text = (e.isDir ? '[D] ' : '    ') + clip(e.name, 38);
				t.alpha = idx == cur ? 1.0 : 0.55;
			} else {
				t.text = '';
			}
		}
	}

	function move(by:Int):Void {
		if (entries.length == 0) return;
		cur += by;
		if (cur < 0) cur = entries.length - 1;
		if (cur >= entries.length) cur = 0;
		refresh();
	}

	function page(by:Int):Void {
		if (entries.length == 0) return;
		cur = Std.int(Math.max(0, Math.min(entries.length - 1, cur + by * ROWS)));
		refresh();
	}

	function accept():Void {
		if (cur >= entries.length) return;
		final e:BrowserEntry = entries[cur];
		if (e.name == '..') {
			loadDir(parentOf(dir));
		} else if (e.isDir) {
			loadDir(dir + e.name + '/');
		} else {
			final zip:String = dir + e.name;
			setStatus('Installing ' + clip(e.name, 30) + ' ...', 'Please wait, do not close the game.');
			// Run next frame so the message above is drawn first.
			pending = function() {
				final r:InstallResult = ModManager.installZip(zip);
				if (r.ok) setStatus('Installed "' + clip(r.name, 26) + '" (' + r.files + ' files)', 'It is enabled in the Mods menu.');
				else setStatus('Install failed:', clip(r.error, 44));
			};
		}
	}

	function useFolder():Void {
		var target:String = dir;
		if (cur < entries.length) {
			final e:BrowserEntry = entries[cur];
			if (e.isDir && e.name != '..') target = dir + e.name + '/';
		}
		if (target == ROOT_DIR) {
			setStatus('Open a folder first, not the SD card root.');
			return;
		}
		final name:String = ModManager.addFolder(target);
		setStatus('Added folder "' + clip(name, 26) + '" as a mod.', 'It is enabled in the Mods menu.');
	}

	override public function update(delta:Int):Void {
		super.update(delta);
		if (CitroG.substate != null) return;

		if (pending != null) {
			final p:Void->Void = pending;
			pending = null;
			p();
			return;
		}

		if (HID.keyPressed(HIDKey.UP)) move(-1);
		if (HID.keyPressed(HIDKey.DOWN)) move(1);
		if (HID.keyPressed(HIDKey.LEFT)) page(-1);
		if (HID.keyPressed(HIDKey.RIGHT)) page(1);
		if (HID.keyPressed(HIDKey.A)) accept();
		if (HID.keyPressed(HIDKey.X)) useFolder();
		if (HID.keyPressed(HIDKey.B)) {
			if (dir == ROOT_DIR) MusicBeatState.switchState(new ModsState());
			else loadDir(parentOf(dir));
		}
		if (HID.keyPressed(HIDKey.Y)) MusicBeatState.switchState(new ModsState());
	}
}
