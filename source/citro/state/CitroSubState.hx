package citro.state;

import backend.CrashHandler;
import citro.backend.CitroColor;
import citro.object.CitroObject;
import citro.object.CitroSprite;


class CitroSubState extends MusicBeatState {
	/** True when the background color fully covers the state below it. */
	public var opaque:Bool = false;
	
	public function new(color:CitroColor = 0x0) {
		super();
		opaque = ((color >> 24) & 0xFF) == 0xFF;

		final y:Int = 2;
		for (i in 0...y) {
			var col:CitroSprite = new CitroSprite();
			col.makeGraphic(400, 240, color);
			col.bottom = i == 1;
			add(col);
		}
	}

	override function destroy() {
		super.destroy();
	}

	
	public function close() {
		destroy();
		CitroG.substate = null;
	}

	override function openSubstate(substate:CitroSubState) {
		return;
		super.openSubstate(substate);
	}

	override function add(member:CitroObject) {
		super.add(member);
	}

	override function create() {
		super.create();
	}

	override function insert(index:Int, member:CitroObject) {
		super.insert(index, member);
	}

	override function update(delta:Int) {
            super.update(delta);
	}
}
