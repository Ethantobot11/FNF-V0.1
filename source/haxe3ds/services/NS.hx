package haxe3ds.services;

import haxe3ds.types.Result;


@:cppInclude("3ds.h")
class NS {
	
	public static inline function init():Result {
		return untyped __cpp__('nsInit');
	}

	
	public static inline function exit() {
		return untyped __cpp__('nsExit()');
	}

	
	public static inline function rebootSystem():Result {
		return untyped __cpp__('NS_RebootSystem()');
	}

	
	public static inline function terminate():Result {
		return untyped __cpp__('NS_TerminateTitle()');
	}
}