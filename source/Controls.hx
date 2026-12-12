package;
import haxe3ds.services.HID;
import haxe3ds.services.HID.HIDKey;

class Controls {
	public var NOTE_LEFT(get, never):Bool;
	public var NOTE_DOWN(get, never):Bool;
	public var NOTE_UP(get, never):Bool;
	public var NOTE_RIGHT(get, never):Bool;
	
	public var NOTE_LEFT_P(get, never):Bool;
	public var NOTE_DOWN_P(get, never):Bool;
	public var NOTE_UP_P(get, never):Bool;
	public var NOTE_RIGHT_P(get, never):Bool;

	public var UI_UP_P(get, never):Bool;
	public var UI_DOWN_P(get, never):Bool;
	public var UI_LEFT_P(get, never):Bool;
	public var UI_RIGHT_P(get, never):Bool;

	public var ACCEPT(get, never):Bool;
	public var BACK(get, never):Bool;
	public var PAUSE(get, never):Bool;

	public function new() {}

	// Hold states
	function get_NOTE_LEFT():Bool return HID.keyDown(HIDKey.X) || HID.keyDown(HIDKey.LEFT);
	function get_NOTE_DOWN():Bool return HID.keyDown(HIDKey.B) || HID.keyDown(HIDKey.DOWN);
	function get_NOTE_UP():Bool return HID.keyDown(HIDKey.Y) || HID.keyDown(HIDKey.UP);
	function get_NOTE_RIGHT():Bool return HID.keyDown(HIDKey.A) || HID.keyDown(HIDKey.RIGHT);

	// Press states
	function get_NOTE_LEFT_P():Bool return HID.keyPressed(HIDKey.X) || HID.keyPressed(HIDKey.LEFT);
	function get_NOTE_DOWN_P():Bool return HID.keyPressed(HIDKey.B) || HID.keyPressed(HIDKey.DOWN);
	function get_NOTE_UP_P():Bool return HID.keyPressed(HIDKey.Y) || HID.keyPressed(HIDKey.UP);
	function get_NOTE_RIGHT_P():Bool return HID.keyPressed(HIDKey.A) || HID.keyPressed(HIDKey.RIGHT);

	// UI Press states
	function get_UI_UP_P():Bool return HID.keyPressed(HIDKey.UP) || HID.keyPressed(HIDKey.Y);
	function get_UI_DOWN_P():Bool return HID.keyPressed(HIDKey.DOWN) || HID.keyPressed(HIDKey.B);
	function get_UI_LEFT_P():Bool return HID.keyPressed(HIDKey.LEFT) || HID.keyPressed(HIDKey.X);
	function get_UI_RIGHT_P():Bool return HID.keyPressed(HIDKey.RIGHT) || HID.keyPressed(HIDKey.A);

	function get_ACCEPT():Bool return HID.keyPressed(HIDKey.A);
	function get_BACK():Bool return HID.keyPressed(HIDKey.B);
	function get_PAUSE():Bool return HID.keyPressed(HIDKey.START) || HID.keyPressed(HIDKey.SELECT);
}