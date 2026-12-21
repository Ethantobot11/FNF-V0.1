package backend;

import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

enum abstract Action(String) to String from String {
	var UI_UP = "ui_up";
	var UI_LEFT = "ui_left";
	var UI_RIGHT = "ui_right";
	var UI_DOWN = "ui_down";
	var NOTE_UP = "note_up";
	var NOTE_LEFT = "note_left";
	var NOTE_RIGHT = "note_right";
	var NOTE_DOWN = "note_down";
	var ACCEPT = "accept";
	var BACK = "back";
	var PAUSE = "pause";
	var RESET = "reset";
}

class Controls {
	public function new() {}
	public function check(action:Action):Bool {
		var binds = ClientPrefs.keyBinds.get(action);
		if (binds == null) return false;
		for (key in binds) {
			if (HID.keyPressed(cast key)) return true;
		}
		return false;
	}

	public function checkHeld(action:Action):Bool {
		var binds = ClientPrefs.keyBinds.get(action);
		if (binds == null) return false;
		for (key in binds) {
			if (HID.keyHeld(cast key)) return true;
		}
		return false;
	}

	public var UI_UP(get, never):Bool; inline function get_UI_UP() return check(Action.UI_UP);
	public var UI_DOWN(get, never):Bool; inline function get_UI_DOWN() return check(Action.UI_DOWN);
	public var UI_LEFT(get, never):Bool; inline function get_UI_LEFT() return check(Action.UI_LEFT);
	public var UI_RIGHT(get, never):Bool; inline function get_UI_RIGHT() return check(Action.UI_RIGHT);

	public var UI_UP_P(get, never):Bool; inline function get_UI_UP_P() return check(Action.UI_UP);
	public var UI_DOWN_P(get, never):Bool; inline function get_UI_DOWN_P() return check(Action.UI_DOWN);
	public var UI_LEFT_P(get, never):Bool; inline function get_UI_LEFT_P() return check(Action.UI_LEFT);
	public var UI_RIGHT_P(get, never):Bool; inline function get_UI_RIGHT_P() return check(Action.UI_RIGHT);

	public var NOTE_UP_P(get, never):Bool; inline function get_NOTE_UP_P() return check(Action.NOTE_UP);
	public var NOTE_DOWN_P(get, never):Bool; inline function get_NOTE_DOWN_P() return check(Action.NOTE_DOWN);
	public var NOTE_LEFT_P(get, never):Bool; inline function get_NOTE_LEFT_P() return check(Action.NOTE_LEFT);
	public var NOTE_RIGHT_P(get, never):Bool; inline function get_NOTE_RIGHT_P() return check(Action.NOTE_RIGHT);

	public var NOTE_UP(get, never):Bool; inline function get_NOTE_UP() return checkHeld(Action.NOTE_UP);
	public var NOTE_DOWN(get, never):Bool; inline function get_NOTE_DOWN() return checkHeld(Action.NOTE_DOWN);
	public var NOTE_LEFT(get, never):Bool; inline function get_NOTE_LEFT() return checkHeld(Action.NOTE_LEFT);
	public var NOTE_RIGHT(get, never):Bool; inline function get_NOTE_RIGHT() return checkHeld(Action.NOTE_RIGHT);

	public var ACCEPT(get, never):Bool; inline function get_ACCEPT() return check(Action.ACCEPT);
	public var BACK(get, never):Bool; inline function get_BACK() return check(Action.BACK);
	public var PAUSE(get, never):Bool; inline function get_PAUSE() return check(Action.PAUSE);
	public var RESET(get, never):Bool; inline function get_RESET() return check(Action.RESET);
}