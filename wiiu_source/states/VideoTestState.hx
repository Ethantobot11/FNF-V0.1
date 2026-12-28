package states;

import citro.CitroG;
import citro.object.CitroText;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

/**
 * Wii U stub: the 3DS hardware MVD video decoder is not available here.
 */
class VideoTestState extends MusicBeatState {
	public function new() {
		super();
	}

	override public function create():Void {
		super.create();
		final t = new CitroText(0, 100, "Video playback is not supported on Wii U");
		t.alignment = CENTER;
		t.scale.set(1.0, 1.0);
		add(t);
		final t2 = new CitroText(0, 130, "Press B to go back");
		t2.alignment = CENTER;
		t2.scale.set(0.7, 0.7);
		add(t2);
	}

	override public function update(delta:Int):Void {
		super.update(delta);
		if (HID.keyPressed(HIDKey.B) || HID.keyPressed(HIDKey.START)) {
			CitroG.switchState(new MainMenuState());
		}
	}
}
