package haxe3ds.applet;

enum abstract SWKBDType(Int) {
	var NORMAL;
	var QWERTY;
	var NUMPAD;
}

typedef SWKBDButtonData = {
	input:String,
	buttonWillSubmit:Bool
}

/**
 * Wii U stub for the 3DS software keyboard (editor text prompts return null,
 * i.e. cancelled).
 */
class SWKBD {
	public var hintText:String = "Enter text here.";
	public var initialText:String = "";
	public var maxTextLen:Int = 64;
	public var type:SWKBDType;
	public var numButtonsM1:Int = 0;
	public var buttonData:Array<SWKBDButtonData> = [
		{input: "OK", buttonWillSubmit: true},
		{input: "", buttonWillSubmit: true},
		{input: "", buttonWillSubmit: true}
	];
	public var multiline:Bool = false;
	public var fixedWidth:Bool = false;
	public var homeMenu:Bool = false;
	public var softwareReset:Bool = false;
	public var powerButton:Bool = false;
	public var darkenTopScreen:Bool = false;
	public var predictiveInput:Bool = true;
	public var defaultQWERTY:Bool = false;
	public var maxDigits:Int = 0;
	public var passwordMode:Int = 0;
	public var validInput:Int = 0;
	public var filterFlags:Array<Dynamic> = [];
	public var callbackFN:String->Dynamic = null;

	public function new(type:SWKBDType = NORMAL, numButtons:Int = 1, maxTextLength:Int = -1) {
		this.type = type;
		this.numButtonsM1 = numButtons;
		this.maxTextLen = maxTextLength;
	}

	public function display():String {
		return null;
	}
}

typedef SWKBDHandler = SWKBD;
