package;

import citro.CitroG;
import citro.object.CitroText;
import citro.object.CitroSprite;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

using StringTools;

/**
 * Mods menu: enable / disable mods, change their priority, and add new ones (zip or folder).
 * Opened from the main menu with Y.
 */
class ModsState extends MusicBeatState {
	static inline var ROWS:Int = 9;

	var cur:Int = 0;
	var top:Int = 0;
	var rows:Array<CitroText> = [];
	var descText:CitroText;
	var infoText:CitroText;

	function label(x:Float, y:Float, text:String, scale:Float, bottomScreen:Bool):CitroText {
		final t:CitroText = new CitroText(x, y, text);
		t.alignment = LEFT;
		t.scale.set(scale, scale);
		t.bottom = bottomScreen;
		add(t);
		return t;
	}

	override public function create():Void {
		setMusic('romfs:/assets/music/freakyMenu.cwav', 1.0, true);
		super.create();

		ModManager.reload();

		final bg:CitroSprite = new CitroSprite(0, 0);
		bg.makeGraphic(CitroG.WIDTH, CitroG.HEIGHT, 0xFF2B2B3A);
		bg.bottom = false;
		add(bg);

		label(10, 6, 'MODS', 0.5, false);
		infoText = label(120, 10, '', 0.35, false);
		for (i in 0...ROWS) rows.push(label(14, 40 + i * 21, '', 0.42, false));

		label(10, 10, 'UP/DOWN  select      A  enable / disable', 0.35, true);
		label(10, 28, 'LEFT/RIGHT  priority (up = wins)', 0.35, true);
		label(10, 46, 'Y  add a mod (.zip or folder)', 0.35, true);
		label(10, 64, 'X  rescan mods folder      B  back', 0.35, true);
		descText = label(10, 110, '', 0.38, true);

		refresh();
	}

	static function clip(s:String, max:Int):String {
		return s.length > max ? s.substr(0, max - 2) + '..' : s;
	}

	function refresh():Void {
		final mods:Array<ModInfo> = ModManager.mods;
		if (cur >= mods.length) cur = mods.length - 1;
		if (cur < 0) cur = 0;
		if (cur < top) top = cur;
		if (cur >= top + ROWS) top = cur - ROWS + 1;

		infoText.text = mods.length + ' mod(s) in sdmc:/FNF/mods';
		for (i in 0...ROWS) {
			final idx:Int = top + i;
			if (idx < mods.length) {
				final m:ModInfo = mods[idx];
				rows[i].text = (m.enabled ? '[ON]  ' : '[OFF] ') + clip(m.name, 32) + (m.external ? ' *' : '');
				rows[i].alpha = idx == cur ? 1.0 : 0.55;
			} else if (idx == 0 && mods.length == 0) {
				rows[i].text = 'No mods yet. Press Y to add one.';
				rows[i].alpha = 1.0;
			} else {
				rows[i].text = '';
			}
		}

		if (mods.length > 0) {
			final m:ModInfo = mods[cur];
			descText.text = m.description != '' ? clip(m.description, 48) : (m.external ? 'External folder (not copied)' : 'No description');
		} else {
			descText.text = '';
		}
	}

	override public function update(delta:Int):Void {
		super.update(delta);
		if (CitroG.substate != null) return;

		final count:Int = ModManager.mods.length;
		if (count > 0 && HID.keyPressed(HIDKey.UP)) {
			cur = (cur - 1 + count) % count;
			refresh();
		}
		if (count > 0 && HID.keyPressed(HIDKey.DOWN)) {
			cur = (cur + 1) % count;
			refresh();
		}
		if (count > 0 && HID.keyPressed(HIDKey.A)) {
			ModManager.setEnabled(cur, !ModManager.mods[cur].enabled);
			CitroG.sound.play('romfs:/assets/sounds/scrollMenu.cwav');
			refresh();
		}
		if (count > 0 && HID.keyPressed(HIDKey.LEFT)) {
			cur = ModManager.move(cur, -1);
			refresh();
		}
		if (count > 0 && HID.keyPressed(HIDKey.RIGHT)) {
			cur = ModManager.move(cur, 1);
			refresh();
		}
		if (HID.keyPressed(HIDKey.X)) {
			ModManager.reload();
			refresh();
		}
		if (HID.keyPressed(HIDKey.Y)) {
			MusicBeatState.switchState(new FileBrowserState());
		}
		if (HID.keyPressed(HIDKey.B)) {
			CitroG.sound.play('romfs:/assets/sounds/cancelMenu.cwav');
			MusicBeatState.switchState(new MainMenuState());
		}
	}
}
