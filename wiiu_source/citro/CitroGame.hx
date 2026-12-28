package citro;

import citro.backend.CitroTimer;
import citro.backend.CitroTween;
import citro.state.CitroState;
import g2x.G2;
import g2x.G2Game;

/**
 * Wii U game loop. Maps the 3DS logical screen (400x240) onto the Wii U
 * TV/GamePad via SDL logical scaling and drives the Citro state tree.
 */
class CitroGame {
	public static var _shouldQuit(get, set):Bool;
	static function get__shouldQuit():Bool return G2Game.shouldQuit;
	static function set__shouldQuit(value:Bool):Bool return G2Game.shouldQuit = value;

	static var inited:Bool = false;

	static function initG2():Void {
		if (inited) return;
		inited = true;
		G2.init("Friday Night Funkin'", 1280, 720);
		G2.setLogicalSize(CitroG.WIDTH, CitroG.HEIGHT);
		G2.clearColor = 0xFF1D1D24;
	}

	static function renderState(state:CitroState):Void {
		if (state == null) return;
		for (member in state.members.copy()) {
			if (member == null) continue;
			if (member.isDestroyed) {
				state.members.remove(member);
				continue;
			}
			member.update();
		}
	}

	public static function start(state:CitroState):Void {
		if (state == null) return;

		initG2();
		(CitroG.state = state).create();

		G2Game.run(
			function(delta:Int) {
				CitroG.deltaTime = delta;
				CitroTimer.update();
				CitroTween.update();
				CitroG.sound.update();
				CitroG.state.update(CitroG.deltaTime);
				if (CitroG.substate != null) CitroG.substate.update(CitroG.deltaTime);
			},
			function() {
				final dt = CitroG.deltaTime;
				if (G2.mirrorPass) CitroG.deltaTime = 0;
				if (CitroG.substate == null || !CitroG.substate.opaque) renderState(CitroG.state);
				if (CitroG.substate != null) renderState(CitroG.substate);
				if (CitroG.globalOverlay != null && !CitroG.globalOverlay.isDestroyed) CitroG.globalOverlay.update();
				if (CitroG.globalOverlay2 != null && !CitroG.globalOverlay2.isDestroyed) CitroG.globalOverlay2.update();
				CitroG.deltaTime = dt;
			}
		);
	}
}
