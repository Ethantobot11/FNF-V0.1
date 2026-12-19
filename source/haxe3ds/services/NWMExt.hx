package haxe3ds.services;

@:cppInclude("3ds.h")
class NWMExt {
	
	@:native("nwmExtInit")
	public static function init() {};

	
	@:native("nwmExtExit")
	public static function exit() {};

	
	public static var wireless(null, set):Bool;
	static function set_wireless(wireless):Bool {
		untyped __cpp__('NWMEXT_ControlWirelessEnabled(wireless)');
		return wireless;
	}
}