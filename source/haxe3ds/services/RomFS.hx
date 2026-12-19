package haxe3ds.services;

#if (!wiiu || !cafe)

import haxe3ds.types.Result;


@:cppInclude("3ds.h")
class RomFS {
	
	public static inline function init():Result {
		return untyped __cpp__('romfsInit()');
	}

	
	public static inline function exit():Result {
		return untyped __cpp__('romfsExit()');
	}
}

#end