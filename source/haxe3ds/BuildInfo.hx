package haxe3ds;

#if (!wiiu || !cafe)

import sys.io.File;


class BuildInfo {
	
	public static var BUILD(get, null):Int;
	static function get_BUILD():Int {
		try {
			return Std.parseInt(File.getContent("romfs:/haxe3ds/build")) ?? -1;
		} catch(e) {
			return -1;
		}
	}

	
	public static var VERSION(get, null):String;
	static function get_VERSION():String {
		try {
			return File.getContent("romfs:/haxe3ds/version");
		} catch(e) {
			return "?";
		}
	}

	
	public static var DATE(get, null):Null<Date>;
	static function get_DATE() {
		try {
			
			
			return Date.fromString(File.getContent("romfs:/haxe3ds/buildDate"));
		} catch(e) {
			return null;
		}
	}
}

#end