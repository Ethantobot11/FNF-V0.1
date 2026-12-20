package editors;

import citro.CitroG;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;
import haxe3ds.applet.SWKBD.SWKBDHandler;
import haxe3ds.applet.SWKBD.SWKBDType;
import sys.io.File;

using StringTools;

class LuaEditorState extends MusicBeatState {
	static inline var ROWS:Int = 12;

	var path:String;
	var lines:Array<String> = [];
	var cur:Int = 0;
	var top:Int = 0;
	var rows:Array<CitroText> = [];
	var pathText:CitroText;
	var statusText:CitroText;
	var skipFrames:Int = 0;

	public function new(path:String) {
		super();
		this.path = path;
	}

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
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF101018);
		bg.bottom = false;
		add(bg);

		pathText = label(8, 6, '', 0.32, false);
		for (i in 0...ROWS) rows.push(label(10, 28 + i * 17, '', 0.36, false));

		label(8, 10, 'UP/DOWN move   LEFT/RIGHT page', 0.32, true);
		label(8, 28, 'A edit line   X insert line   Y delete line', 0.32, true);
		label(8, 46, 'START save   SELECT open another file', 0.32, true);
		label(8, 64, 'B back', 0.32, true);
		statusText = label(8, 92, '', 0.34, true);

		reload();
	}

	function reload():Void {
		try {
			lines = File.getContent(path).split('\n');
		} catch (e:Dynamic) {
			lines = [];
			if (statusText != null) statusText.text = 'Could not read the file.';
		}
		for (i in 0...lines.length) lines[i] = lines[i].replace('\r', '');
		if (lines.length == 0) lines.push('');
		cur = 0;
		top = 0;
		refresh();
	}

	static function clip(s:String, max:Int):String {
		return s.length > max ? s.substr(0, max - 2) + '..' : s;
	}

	function refresh():Void {
		pathText.text = clip(path, 52);
		if (cur < top) top = cur;
		if (cur >= top + ROWS) top = cur - ROWS + 1;
		for (i in 0...ROWS) {
			final idx:Int = top + i;
			if (idx < lines.length) {
				rows[i].text = (idx == cur ? '> ' : '  ') + clip(lines[idx], 44);
				rows[i].alpha = idx == cur ? 1.0 : 0.6;
			} else {
				rows[i].text = '';
			}
		}
		statusText.text = 'line ' + (cur + 1) + '/' + lines.length;
	}

	function move(by:Int):Void {
		if (lines.length == 0) return;
		cur += by;
		if (cur < 0) cur = 0;
		if (cur >= lines.length) cur = lines.length - 1;
		refresh();
	}

	function editLine():Void {
		if (cur >= lines.length) return;
		final kb:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 512);
		kb.hintText = 'Edit line ' + (cur + 1);
		kb.initialText = lines[cur];
		final result:String = kb.display();
		skipFrames = 6;
		if (result != null) {
			lines[cur] = result;
			refresh();
		}
	}

	function insertLine():Void {
		final kb:SWKBDHandler = new SWKBDHandler(SWKBDType.QWERTY, 1, 512);
		kb.hintText = 'New line after ' + (cur + 1);
		kb.initialText = '';
		final result:String = kb.display();
		skipFrames = 6;
		if (result != null) {
			lines.insert(cur + 1, result);
			cur++;
			refresh();
		}
	}

	function deleteLine():Void {
		if (lines.length <= 1) return;
		lines.splice(cur, 1);
		if (cur >= lines.length) cur = lines.length - 1;
		refresh();
	}

	static function mkdirs(dir:String):Void {
		#if sys
		if (dir == null || dir.length == 0 || sys.FileSystem.exists(dir)) return;
		mkdirs(dir.substr(0, dir.lastIndexOf('/')));
		sys.FileSystem.createDirectory(dir);
		#end
	}

	function save():Void {
		try {
			var target:String = path;
			if (path.startsWith('romfs:')) {
				// RomFS is read-only on 3DS. Save an override in a mod folder
				// instead; ModManager loads it on the next launch.
				var idx:Int = path.indexOf('/assets/');
				var rel:String = idx == -1 ? path.substr(path.lastIndexOf('/') + 1) : path.substr(idx + 8);
				target = 'sdmc:/FNF/mods/editor_override/' + rel;
				mkdirs(target.substr(0, target.lastIndexOf('/')));
			}
			File.saveContent(target, lines.join('\n'));
			statusText.text = target == path ? 'Saved ' + lines.length + ' lines' : 'Saved override: ' + clip(target, 36);
		} catch (e:Dynamic) {
			statusText.text = 'Save failed: ' + clip(Std.string(e), 40);
		}
	}

	function pickOther():Void {
		FileBrowserState.pickExtensions = ['.lua'];
		FileBrowserState.onFilePicked = function(p:String) {
			CitroG.switchState(new LuaEditorState(p));
		};
		CitroG.switchState(new FileBrowserState());
	}

	override public function update(delta:Int):Void {
		super.update(delta);
		if (CitroG.substate != null) return;
		if (skipFrames > 0) {
			skipFrames--;
			return;
		}

		if (HID.keyPressed(HIDKey.UP)) move(-1);
		if (HID.keyPressed(HIDKey.DOWN)) move(1);
		if (HID.keyPressed(HIDKey.LEFT)) move(-ROWS);
		if (HID.keyPressed(HIDKey.RIGHT)) move(ROWS);

		if (HID.keyPressed(HIDKey.A)) editLine();
		else if (HID.keyPressed(HIDKey.X)) insertLine();
		else if (HID.keyPressed(HIDKey.Y)) deleteLine();
		else if (HID.keyPressed(HIDKey.START)) save();
		else if (HID.keyPressed(HIDKey.SELECT)) pickOther();
		else if (HID.keyPressed(HIDKey.B)) CitroG.switchState(new EditorMenuState());
	}
}
